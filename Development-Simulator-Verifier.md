# Simulator Verifier

SimulatorVerifier is a local Windows developer tool for checking existing simulator artifacts without launching ActivityRunner or opening a viewer. It replaces the retired Contrib SimulatorTester; its command syntax and exit codes are different. It is not shipped with the desktop binaries or published to a package feed.

**On this page:** [Run from a source build](#run-from-a-source-build) · [Compare a save and replay](#compare-a-save-and-replay) · [Verify journal recovery](#verify-journal-recovery) · [Read automation results](#read-automation-results) · [Run the local smoke test](#run-the-local-smoke-test)

## Run from a source build

Use Windows and the .NET SDK required by your FTS checkout. From the repository root in PowerShell, build and run the project in one command:

```powershell
dotnet run --project .\Source\SimulatorVerifier -- --help
```

From the solution directory (`Source`), use `dotnet run --project .\SimulatorVerifier -- --help`. Replace `--help` with a verifier command and its arguments; the standalone `--` separates those arguments from `dotnet run` options. Add `--no-build` before the separator to reuse an up-to-date build.

For automation, use the built `SimulatorVerifier.exe` directly so build messages and failures are separate from the verifier's stdout and exit code. No package, tool installation, or launcher alias is needed. After a Debug solution build, resolve the executable from the repository root:

```powershell
$verify = (Resolve-Path .\Source\SimulatorVerifier\bin\Debug\net10.0-windows\SimulatorVerifier.exe).Path
& $verify --help
```

If you haven't built the solution, build just this project with `dotnet build .\Source\SimulatorVerifier -c Debug` first. The examples below use `$verify` to invoke that executable.

If you previously used `dotnet tool exec` or an installed `fts-verify` launcher, point your scripts at `SimulatorVerifier.exe` instead. When calling the executable directly, omit the standalone `--`.

## Compare a save and replay

Keep the `.save` and same-stem `.replay` together. Use a pair produced by a compatible FTS build and make the original route, scenario, and rolling stock available to the selected profile. This example accepts a final train-front position within `1` meter of the saved position:

```powershell
& $verify compare-save '.\case\run.save' --max-distance-m 1 --profile 'VerifierTest' --data-root '.\case\user-data' --json
```

The command replays from the scenario start, requires the replay to reach the saved marker, and compares the final train-front position. A match does **not** establish that all simulator state or replay behavior is identical. For a manual run, omit `--json`; `compare-save --verbose` adds environment and timing details in text mode. The distance is a result value, not the process exit code.

`compare-save` requires a supported MemoryPack replay companion; it does not read older BinaryFormatter `.replay` files. In ActivityRunner, a compatible `.save` can still be resumed without its companion. See [Game saves and manual replay](Content-Storage#game-saves-and-manual-replay).

## Verify journal recovery

Use inactive **Explore** artifacts. Pass the root `.journal` file for a single-segment session, with its same-stem `.baseline` next to it, or pass a folder containing the whole retained chain. In a folder, pairs must start at `0001.journal` / `0001.baseline` and continue in order without gaps. A successor segment cannot be verified alone.

For a session in the standard recovery location, pass just its folder name: a 32-character GUID without hyphens. `verify-journal` looks it up under `<user-data-root>\Recovery`, using `--data-root` if specified. Use an explicit path (for example, `.\<session-id>`) for a copy elsewhere.

If a bare name does not resolve, check that you copied all 32 hexadecimal characters or that the relative path exists. A shortened ID is not searched as a prefix.

If you do not know the expected values, start with `inspect-journal`. It accepts the same inputs and reports the recovered cutoff, brake, and torn-tail flag without comparing expectations. Its default margin is 10 simulation seconds, shared with ActivityRunner; override it with `--margin` when needed.

```powershell
& $verify inspect-journal $sessionId --json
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

After building `Source\FreeTrainSimulator.slnx`, the two smoke cases run automatically in local Test Explorer and `dotnet test` runs that include them. They use the verifier from the same build configuration as the test assembly. To run only these cases after a Debug solution build, use this command from the repository root:

```powershell
dotnet test .\Source\Test\Tests.FreeTrainSimulator\Tests.FreeTrainSimulator.csproj --no-build --filter 'FullyQualifiedName~SimulatorVerifierRecoversDisposableJournalInFreshProcessesAsync'
```

Expect two passed cases. If you want to use a different compatible build, set `FTS_VERIFIER_EXECUTABLE` to its executable path. The tests fail with the expected path if the local verifier is missing, rather than silently skipping.

CI skips the subprocess cases even when the verifier is available; the in-process recovery tests still run there. The smoke creates disposable synthetic content, profiles, and artifacts without using the real user store. It verifies recovery both after and exactly at a segment handoff. At the handoff, inputs at the cutoff clock must not take effect. It also checks brake-only and multiple mismatches, default and explicit inspection margins, a torn tail, reported errors, and save comparison. No installed routes are needed.

**What still needs desktop validation:** Run ActivityRunner with representative installed content to check the viewer, desktop recording and recovery wiring, the torn-tail warning, and the handoff back to live controls. **Menu > Test Activities** still launches ActivityRunner; SimulatorVerifier does not replace that path.
