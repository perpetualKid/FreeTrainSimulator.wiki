# Simulator Verifier

SimulatorVerifier is a local Windows developer tool for checking existing simulator artifacts without launching ActivityRunner or opening a viewer. It replaces the retired Contrib SimulatorTester; its command syntax and exit codes are different. It is not shipped with the desktop binaries or published to a package feed.

**On this page:** [Run from a source build](#run-from-a-source-build) · [Run the local package](#run-the-local-package) · [Compare a save and replay](#compare-a-save-and-replay) · [Verify journal recovery](#verify-journal-recovery) · [Read automation results](#read-automation-results) · [Run the local smoke test](#run-the-local-smoke-test)

## Run from a source build

For day-to-day development, run `SimulatorVerifier.exe` directly. No package, tool installation, or launcher alias is needed. Use Windows and the .NET SDK required by your FTS checkout. The verifier targets `net10.0-windows`. From the repository root in PowerShell:

```powershell
dotnet build .\Source\SimulatorVerifier\SimulatorVerifier.csproj -c Debug
$verify = (Resolve-Path .\Source\SimulatorVerifier\bin\Debug\net10.0-windows\SimulatorVerifier.exe).Path
& $verify --help
```

If you already built the Debug solution, skip the build command. The examples below use `$verify` to invoke that executable.

## Run the local package

To try the packaged artifact without installing it, use `dotnet tool exec` with the local package directory and the **package ID**, `FreeTrainSimulator.SimulatorVerifier.Tool`:

```powershell
dotnet msbuild Source\SimulatorVerifier\SimulatorVerifier.csproj /t:PackLocalTool /p:Configuration=Release /restore
dotnet tool exec FreeTrainSimulator.SimulatorVerifier.Tool --source .\artifacts\SimulatorVerifier --prerelease -- --help
```

The standalone `--` separates .NET options from verifier arguments. Development package versions have a prerelease suffix even when built in Release configuration. Use `--prerelease` to allow .NET to select one, or omit it and specify the exact version as `FreeTrainSimulator.SimulatorVerifier.Tool@<version>` using the version shown by the pack command.

If `dotnet tool exec` shows an older command list after repacking, it may have cached the previous build under the same version. Run the freshly built executable directly, or pass `/p:LocalToolPackageVersion=<unused-version>` to the pack command and execute that exact version.

## Install locally

For repeated use, you can optionally install the package into a local directory. `fts-verify` is the command name declared in the tool metadata. .NET uses it to generate `fts-verify.exe` on installation; it is not a shell alias or a checked-in wrapper. Neither direct execution nor `dotnet tool exec` requires you to invoke it by that name.

```powershell
dotnet tool install --tool-path artifacts\tools\SimulatorVerifier --source artifacts\SimulatorVerifier --prerelease FreeTrainSimulator.SimulatorVerifier.Tool
$verify = (Resolve-Path .\artifacts\tools\SimulatorVerifier\fts-verify.exe).Path
& $verify --help
```

No global installation or `PATH` change is needed. If the local source contains several builds, use `--version` to select the one you just packed. Uninstall the local copy when you no longer need it:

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

For a session in the standard recovery location, pass just its folder name: a 32-character GUID without hyphens. `verify-journal` looks it up under `<user-data-root>\Recovery`, using `--data-root` if specified. Use an explicit path (for example, `.\<session-id>`) for a copy elsewhere. When using `dotnet tool exec`, write `-- verify-journal`, not `-- --verify-journal`.

If a bare name does not resolve, check that you copied all 32 hexadecimal characters or that the relative path exists. A shortened ID is not searched as a prefix.

If you do not know the expected values, start with `inspect-journal`. It accepts the same inputs and reports the recovered cutoff, brake, and torn-tail flag without comparing expectations. Its default margin is 10 simulation seconds, shared with ActivityRunner; override it with `--margin` when needed.

```powershell
dotnet tool exec FreeTrainSimulator.SimulatorVerifier.Tool --source .\artifacts\SimulatorVerifier --prerelease -- inspect-journal $sessionId --json
```

Set `$sessionId` to the recovery folder name. A successful inspection has exit code `0`, outcome `inspected`, and `expected: null`; it is not a verification pass. For `verify-journal`, get expectations from a controlled fixture or trusted baseline, and use the same margin.

```powershell
& $verify verify-journal '.\case\session' --margin 0.125 --expect-clock 43200.875 --expect-brake 0.85 --expect-torn-tail false --profile 'VerifierTest' --data-root '.\case\user-data' --json
```

The values above are from the synthetic smoke fixture, not defaults. Supply expectations for your session. The cutoff is the committed journal horizon minus `--margin` simulation seconds, clamped to the first segment's starting clock. The cutoff is **exclusive**: inputs at the cutoff are not applied. The verifier compares the simulation clock (within `0.000001` seconds), the train-brake controller value (within `0.001`, not a pressure or percentage), and whether it found an incomplete final write. A torn tail is allowed only on the final segment and does not extend the committed horizon. Use `--expect-torn-tail true` to assert that condition; work on disposable copies, not a live recording.

For both commands, `--profile` defaults to the current [[profile|Profiles]] in the selected store. `--data-root` points to the FTS **user-data root**, not its `Content` subfolder. Use a disposable root containing the needed profile and content registration/models; an empty root does not provide the source content. Omit the override only when you intend to use the configured FTS user-data store. Use the same profile settings and content as the original run for meaningful comparisons.

## Read automation results

Use `--json` on verification calls to get one versioned result on stdout. Read the process exit code (`$LASTEXITCODE` in PowerShell), and parse the JSON when you need the measurements or diagnostics. Do not parse the human-readable `message` for decisions.

| Exit code | JSON `outcome` | Meaning |
| --- | --- | --- |
| `0` | `passed` / `inspected` | Measurements match expectations, or inspection completed without a comparison. |
| `1` | `mismatch` | Verification ran, but at least one expectation did not match. |
| `2` | `invalid-arguments` | Command-line arguments could not be parsed or validated. |
| `3` | `error` | The verifier reported an input, setup, or replay failure. |

The result includes `schema`, `command`, `outcome`, `exitCode`, `actual`, `expected`, and `message`. The schema IDs are `fts-verify/save-v1`, `fts-verify/journal-v1`, and `fts-verify/cli-v1` (argument errors). `actual` and `expected` can be null when values are unavailable. Help and version output are not verification results.

Journal results also include a `diagnostics` object. `marginSeconds` is the effective margin in simulation seconds, including the inspection default when no margin is supplied. It's reported even when a valid invocation subsequently fails to recover the input. `mismatchedFields` lists all failed comparisons in `cutoffClock`, `brake`, `tornTail` order. It is `[]` for a match and `null` for inspection or a reported recovery error, where no comparison ran. For example, a brake-only mismatch (exit `1`) includes:

```json
{"diagnostics":{"marginSeconds":0.125,"mismatchedFields":["brake"]}}
```

Read the fields your script needs and ignore unknown fields. `diagnostics` is an additive field in `journal-v1`; older builds may omit it. Save comparison and command-line argument errors do not include it. The diagnostics do not identify the selected segment or committed horizon.

## Run the local smoke test

After a local Debug build of the solution, run this one line from the repository root in PowerShell. It uses the existing build outputs; no tool package is needed.

```powershell
dotnet test .\Source\Test\Tests.FreeTrainSimulator\Tests.FreeTrainSimulator.csproj --no-build --filter 'FullyQualifiedName~SimulatorVerifierRecoversDisposableJournalInFreshProcessesAsync' --environment "FTS_VERIFIER_EXECUTABLE=$PWD\Source\SimulatorVerifier\bin\Debug\net10.0-windows\SimulatorVerifier.exe"
```

Expect one passed test. `--environment` sets the opt-in for this test invocation only. If you built only the verifier project, omit `--no-build` so the test project is built too. To smoke-test the package instead, replace the executable path with the installed `fts-verify.exe` path from [installation](#install-locally).

Without `FTS_VERIFIER_EXECUTABLE`, the subprocess test is skipped; normal CI still runs the in-process recovery tests. The smoke creates disposable synthetic content, profiles, and artifacts without using the real user store. It verifies recovery both after and exactly at a segment handoff. At the handoff, inputs at the cutoff clock must not take effect. It also checks brake-only and multiple mismatches, default and explicit inspection margins, a torn tail, reported errors, and save comparison. No installed routes are needed.

**What still needs desktop validation:** Run ActivityRunner with representative installed content to check the viewer, desktop recording and recovery wiring, the torn-tail warning, and the handoff back to live controls. **Menu > Test Activities** still launches ActivityRunner; `fts-verify` does not replace that path.