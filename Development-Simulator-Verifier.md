# Simulator Verifier

SimulatorVerifier is the Free Train Simulator developer tool behind `fts-verify`. It verifies existing simulator artifacts without launching ActivityRunner or opening a viewer. It replaces the retired Contrib SimulatorTester; its command syntax and exit codes are different. It is built on demand for local Windows development, not shipped with the desktop binaries or published to a package feed.

**On this page:** [Install locally](#install-locally) · [Compare a save and replay](#compare-a-save-and-replay) · [Verify journal recovery](#verify-journal-recovery) · [Read automation results](#read-automation-results) · [Run the local smoke test](#run-the-local-smoke-test)

## Install locally

Use Windows and the .NET SDK required by your FTS checkout. The verifier targets `net10.0-windows`. From the repository root in PowerShell:

```powershell
dotnet msbuild Source\SimulatorVerifier\SimulatorVerifier.csproj /t:PackLocalTool /p:Configuration=Release /restore
dotnet tool install --tool-path artifacts\tools\SimulatorVerifier --add-source artifacts\SimulatorVerifier --prerelease FreeTrainSimulator.SimulatorVerifier.Tool
$verify = (Resolve-Path .\artifacts\tools\SimulatorVerifier\fts-verify.exe).Path
& $verify --help
```

The first command packs the tool locally; the second installs it into an explicit directory and lets .NET generate the `fts-verify.exe` launcher. No global installation or `PATH` change is needed. To retest a rebuilt package with the same version, uninstall the existing copy before reinstalling. If the local source contains several builds, use `--version` with the version you just packed to select it explicitly.

```powershell
dotnet tool uninstall --tool-path artifacts\tools\SimulatorVerifier FreeTrainSimulator.SimulatorVerifier.Tool
```

## Compare a save and replay

Keep the `.save` and same-stem `.replay` together. Use a pair produced by a compatible FTS build and make the original route, scenario, and rolling stock available to the selected profile. This example accepts a final train-front position within `1` meter of the saved position:

```powershell
& $verify compare-save '.\case\run.save' --max-distance-m 1 --profile 'VerifierTest' --data-root '.\case\user-data' --json
```

The command replays from the scenario start, requires the replay to reach the saved marker, and compares the final train-front position. A match does **not** establish that all simulator state or replay behavior is identical. For a manual run, omit `--json`; `compare-save --verbose` adds environment and timing details in text mode. The distance is a result value, not the process exit code.

## Verify journal recovery

Use inactive **Explore** artifacts. Pass the root `.journal` file for a single-segment session, with its same-stem `.baseline` next to it, or pass a folder containing the whole retained chain. In a folder, pairs must start at `0001.journal` / `0001.baseline` and continue in order without gaps. A successor segment cannot be verified alone.

```powershell
& $verify verify-journal '.\case\session' --margin 0.125 --expect-clock 43200.875 --expect-brake 0.85 --expect-torn-tail false --profile 'VerifierTest' --data-root '.\case\user-data' --json
```

The values above are from the synthetic smoke fixture, not defaults. Supply expectations for your session. The cutoff is the committed journal horizon minus `--margin` simulation seconds, clamped to the first segment's starting clock. The cutoff is **exclusive**: inputs at the cutoff are not applied. The verifier compares the simulation clock (within `0.000001` seconds), the train-brake controller value (within `0.001`, not a pressure or percentage), and whether it found an incomplete final write. A torn tail is allowed only on the final segment and does not extend the committed horizon. Use `--expect-torn-tail true` to assert that condition; work on disposable copies, not a live recording.

For both commands, `--profile` defaults to the current [[profile|Profiles]] in the selected store. `--data-root` points to the FTS **user-data root**, not its `Content` subfolder. Use a disposable root containing the needed profile and content registration/models; an empty root does not provide the source content. Omit the override only when you intend to use the configured FTS user-data store. Use the same profile settings and content as the original run for meaningful comparisons.

## Read automation results

Use `--json` on verification calls to get one versioned result on stdout. Read the process exit code (`$LASTEXITCODE` in PowerShell), and parse the JSON when you need the measurements or diagnostics. Do not parse the human-readable `message` for decisions.

| Exit code | JSON `outcome` | Meaning |
| --- | --- | --- |
| `0` | `passed` | Measurements match the expectations. |
| `1` | `mismatch` | Verification ran, but at least one expectation did not match. |
| `2` | `invalid-arguments` | Command-line arguments could not be parsed or validated. |
| `3` | `error` | The verifier reported an input, setup, or replay failure. |

The result includes `schema`, `command`, `outcome`, `exitCode`, `actual`, `expected`, and `message`. The schema IDs are `fts-verify/save-v1`, `fts-verify/journal-v1`, and `fts-verify/cli-v1` (argument errors). `actual` and `expected` can be null when values are unavailable. Help and version output are not verification results.

## Run the local smoke test

From the repository root, using the `$verify` path from [installation](#install-locally):

```powershell
$env:FTS_VERIFIER_EXECUTABLE = $verify
try {
	dotnet test Source\Test\Tests.FreeTrainSimulator\Tests.FreeTrainSimulator.csproj --filter 'FullyQualifiedName~SimulatorVerifierRecoversDisposableJournalInFreshProcessesAsync'
} finally {
	Remove-Item Env:\FTS_VERIFIER_EXECUTABLE
}
```

The executable can also be an explicitly built `SimulatorVerifier.exe`. Without `FTS_VERIFIER_EXECUTABLE`, the subprocess test is skipped; normal CI still runs the in-process recovery tests. The smoke creates disposable synthetic content, profiles, and artifacts without using the real user store. It runs the verifier in fresh processes for a matching cutoff and brake state, a deliberately wrong brake expectation, and a copied journal with a torn tail. It also checks a matching save/replay pair, a save duration inconsistent with the replay marker, and a malformed save. No installed routes are needed.

**What still needs desktop validation:** Run ActivityRunner with representative installed content to check the viewer, desktop recording and recovery wiring, the torn-tail warning, and the handoff back to live controls. **Menu > Test Activities** still launches ActivityRunner; `fts-verify` does not replace that path.