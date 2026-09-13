[CmdletBinding()]
param(
    [string]$WikiRoot,
    [switch]$AllMarkdown
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($WikiRoot)) {
    $WikiRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
}

if ($AllMarkdown) {
    $files = Get-ChildItem -LiteralPath $WikiRoot -Filter '*.md' -File
}
else {
    $files = @(
        Get-Item -LiteralPath (Join-Path $WikiRoot '_Sidebar.md')
        Get-ChildItem -LiteralPath $WikiRoot -Filter 'MSTS-*.md' -File
    )
}

$brokenLinks = [System.Collections.Generic.List[object]]::new()
$unsafeTableLinks = [System.Collections.Generic.List[object]]::new()
$checkedLinks = 0
$wikiLinkPattern = '\[\[(?<body>[^\]]+)\]\]'
$markdownLinkPattern = '(?<!\!)\[[^\]]+\]\((?<target>[^)\s]+)\)'

foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    $textForLinks = [regex]::Replace($text, '`[^`\r\n]*`', '')
    $lineNumber = 0
    foreach ($line in $textForLinks -split "`r?`n") {
        $lineNumber++
        if ($line -match '^\s*\|.*\[\[[^\]]+\|[^\]]+\]\].*\|') {
            $unsafeTableLinks.Add([pscustomobject]@{
                    Source = $file.Name
                    Line   = $lineNumber
                })
        }

        if ($line -match '^\s*\|') {
            foreach ($match in [regex]::Matches($line, $markdownLinkPattern)) {
                $target = ($match.Groups['target'].Value -split '[#?]', 2)[0].Trim()
                if (-not $target -or $target -match '^[a-z]+:' -or $target -match '^#') {
                    continue
                }

                $checkedLinks++
                $targetFile = if ($target.EndsWith('.md')) { $target } else { "$target.md" }
                if (-not (Test-Path -LiteralPath (Join-Path $WikiRoot $targetFile))) {
                    $brokenLinks.Add([pscustomobject]@{
                            Source   = $file.Name
                            Target   = $target
                            Expected = $targetFile
                        })
                }
            }
        }
    }

    foreach ($match in [regex]::Matches($textForLinks, $wikiLinkPattern)) {
        $parts = $match.Groups['body'].Value -split '\|', 2
        $target = if ($parts.Count -eq 2) { $parts[1] } else { $parts[0] }
        $target = ($target -split '#', 2)[0].Trim()

        if (-not $target -or $target -match '^[a-z]+:' -or $target -match '^\.') {
            continue
        }

        $checkedLinks++
        $targetFile = if ($target.EndsWith('.md')) { $target } else { "$target.md" }
        if (-not (Test-Path -LiteralPath (Join-Path $WikiRoot $targetFile))) {
            $brokenLinks.Add([pscustomobject]@{
                    Source   = $file.Name
                    Target   = $target
                    Expected = $targetFile
                })
        }
    }
}

if ($unsafeTableLinks.Count -gt 0) {
    $unsafeTableLinks | Format-Table -AutoSize
    throw "$($unsafeTableLinks.Count) wiki link(s) contain raw table separators; use Markdown links inside tables."
}

if ($brokenLinks.Count -gt 0) {
    $brokenLinks | Format-Table -AutoSize
    throw "$($brokenLinks.Count) unresolved wiki link(s) found."
}

Push-Location $WikiRoot
try {
    & git diff --check
    if ($LASTEXITCODE -ne 0) {
        throw 'git diff --check failed.'
    }
}
finally {
    Pop-Location
}

Write-Output "Validated $($files.Count) files and $checkedLinks internal wiki links."