# Simulator Verifier

SimulatorVerifier is a local Windows developer tool for checking existing simulator artifacts without launching ActivityRunner or opening a viewer. It replaces the retired Contrib SimulatorTester; its command syntax and exit codes are different. It is not shipped with the desktop binaries or published to a package feed.

**On this page:** [Run from a source build](#run-from-a-source-build) · [Compare a save and replay](#compare-a-save-and-replay) · [Verify journal recovery](#verify-journal-recovery) · [Inspect an exact save marker](#inspect-an-exact-save-marker) · [Read automation results](#read-automation-results) · [Run the local smoke test](#run-the-local-smoke-test)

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

New Explore runs with a successfully started journal use that journal instead of a `.replay` companion. For a journal-backed save with a committed marker, use [`inspect-marker`](#inspect-an-exact-save-marker) instead.

## Verify journal recovery

Use inactive **Explore** artifacts. Pass the root `.journal` file for a single-segment session, with its same-stem `.baseline` and any `.journal.*.part` continuation files next to it, or pass a folder containing the whole retained chain. In a folder, pairs must start at `0001.journal` / `0001.baseline` and continue in order without gaps. Physical continuations do not count as additional segments and are not passed individually. A successor snapshot segment cannot be verified alone.

For a recording in the standard session root, pass just its folder name: a 32-character GUID without hyphens. `verify-journal` looks it up under `<user-data-root>\Sessions`, using `--data-root` if specified. Use an explicit path (for example, `.\<session-id>`) for a copy elsewhere.

If a bare name does not resolve, check that you copied all 32 hexadecimal characters or that the relative path exists. A shortened ID is not searched as a prefix.

If you do not know the expected values, start with `inspect-journal`. It accepts the same inputs and reports the recovered cutoff, brake, and torn-tail flag without comparing expectations. Its default margin is 10 simulation seconds, shared with ActivityRunner; override it with `--margin` when needed.

```powershell
& $verify inspect-journal $runId --json
```

Set `$runId` to the GUID-only recovery folder name, not the GUID in the timestamped shared session folder. A successful inspection has exit code `0`, outcome `inspected`, and `expected: null`; it is not a verification pass. For `verify-journal`, get expectations from a controlled fixture or trusted baseline, and use the same margin.

```powershell
& $verify verify-journal '.\case\session' --margin 0.125 --expect-clock 43200.875 --expect-brake 0.85 --expect-torn-tail false --profile 'VerifierTest' --data-root '.\case\user-data' --json
```

   The values above are from the synthetic smoke fixture, not defaults. Supply expectations for your session. Recover rewinds `--margin` simulation seconds from the committed journal horizon, no earlier than the start of the first segment. The cutoff is **exclusive**: inputs at the cutoff are not applied. Debug route-clock shifts do not add or subtract elapsed simulation time. `--expect-clock` is the native route clock at the cutoff, including only the shifts before it. The verifier compares that clock (within `0.000001` seconds), the train-brake controller value (within `0.001`, not a pressure or percentage), and whether it found an incomplete final write. A torn tail is allowed only on the final segment and does not extend the committed horizon. Use `--expect-torn-tail true` to assert that condition; work on disposable copies, not a live recording.

For both commands, `--profile` defaults to the current [[profile|Profiles]] in the selected store. `--data-root` points to the FTS **user-data root**, not its `Content` subfolder. Use a disposable root containing the needed profile and content registration/models; an empty root does not provide the source content. Omit the override only when you intend to use the configured FTS user-data store. Use the same profile settings and content as the original run for meaningful comparisons.

## Inspect an exact save marker

For a save captured while Explore recording was active, use the generated checkpoint GUID from the end of the save name and the original journal or session folder:

```powershell
& $verify inspect-marker '.\case\session' --checkpoint $checkpointId --json
```

For a save with marker metadata, pass its `.save` path instead. The verifier checks the save's SHA-256 digest, finds the original session under the selected data root, and verifies a committed marker for that session and clock. It does not use this save as a replay starting point.

This is a diagnostic check, not a desktop launch check. ActivityRunner's **Replay from Start** also checks save-mode eligibility and the original recording profile. A successful inspection does not mean ActivityRunner will open the save. By contrast, `--from-save` below restores a starting snapshot at a validated handoff.

```powershell
& $verify inspect-marker '.\case\Checkpoint.save' --json
```

By default this replays from the journal origin to the committed marker, including commands ordered before it at the same clock and excluding commands ordered after it. The chain must be intact through the complete batch containing the marker. Damage in a later batch or a missing later segment does not invalidate that prefix; successful marker inspection says nothing about the later history. For a recorded-cadence chain, `--from-segment 2` starts at the second retained baseline instead; supply the chain from the origin through the marker and select a baseline that precedes the marker in journal order.

For eligible authored Activities with AI traffic, use local origin marker inspection without alternate-start options. A successful result remains `0` / `inspected` and includes `activityTrafficBestEffort: true` in `fts-verify/marker-v1` JSON: reaching the marker does not establish that AI traffic or signals match the original run. An absent field means no warning was reported (older builds omit it); it is not evidence of fidelity. These journals do not support crash Recover.

To create interim checkpoints, launch `ActivityRunner.exe --profile "Driver" --interim-journal-checkpoints` for a new single-player **Explore in Activity Mode** run with recovery recording enabled. This pilot targets five minutes of simulation time, and can also capture at F2 when the writer is ready. It only takes snapshots at safe boundaries on the original journal segment: one single-car diesel, clear weather, simple adhesion, no activity randomization, and no scripted signalling. If no checkpoint can be taken, the standalone save and journal marker remain independent of it. Two rotating local files keep the checkpoint disk budget bounded without using handoff slots. Desktop and verifier Recover can use a validated checkpoint strictly before the rewind cutoff; one at the cutoff is not eligible. The shortcut cannot be used when the prefix requires native adhesion or weather validation. Plain Explore journals in the single-car diesel draw scope do not publish or use interim checkpoints: a digest-bound checkpoint cannot prove that a required draw is present or that a legacy redraw would not have raised a warning. Recovery still uses the normal retained-segment rules. Older experimental sidecars are skipped; the committed journal and standalone saves remain usable.

Use `--use-interim-checkpoints` to try a local interim checkpoint as a replay starting point without skipping journal validation:

```powershell
& $verify inspect-marker '.\case\session' --checkpoint $checkpointId --use-interim-checkpoints --json
& $verify inspect-marker '.\case\Checkpoint.save' --use-interim-checkpoints --json
```

The verifier still validates the full journal prefix from the origin through the complete batch containing the destination marker. Interim checkpoint sidecars are optional, local-only artifacts, not required journal files or part of a portable replay. If no checkpoint is usable, the verifier replays from the origin and reports the fallback. A checkpoint cannot make a damaged or missing required journal prefix valid. The option cannot be combined with `--from-save`, `--from-segment`, or `--from-trusted-segment`; a bound `.save` as the destination is still supported.

For this mode, marker JSON `diagnostics` reports `interimCheckpointSegment` and `interimCheckpointBatch` for the selected checkpoint (both `null` on fallback), `fellBackToOrigin`, and `earlierHistoryVerified: true`. `journalFrameBytes` counts validated batch frames, including those before the selected checkpoint. `spoolBytes` counts logical playback spool writes. Neither value measures total disk I/O. In text mode, the success message reports the selected checkpoint or origin fallback.

For a comparison, run both modes in fresh processes against the same committed marker and compare their `actual` results. Check that the interim run selected a checkpoint rather than falling back. On Train Test Railway, a stationary single Dash 9 run produced 6,332-byte sidecars and took 1.4–1.7 ms per snapshot capture and encoding, excluding publication. Five runs per mode reached the same marker with identical reported state: median process time was 2.00 s from origin and 1.56 s using a checkpoint, with the full prefix still verified. This is one opt-in pilot result, not a desktop performance promise or a basis for changing the interval.

To measure a fast start from an existing local handoff, use a session folder, session ID, or bound destination save with `--from-trusted-segment`:

```powershell
& $verify inspect-marker '.\case\session' --checkpoint $checkpointId --from-trusted-segment 2 --json
```

Use this only with inactive artifacts whose selected handoff you trust. The verifier checks the baseline checksum, matches the snapshot to its journal header, and validates the journal from that handoff through the complete batch containing the marker. It does not read the earlier pairs or prove how the handoff was produced. A missing or invalid required file prevents replay; there is no fallback. JSON `diagnostics` reports `trustedSegment`, `earlierHistoryVerified: false`, `journalFrameBytes` (validated batch frames only, excluding headers and baseline data), and `spoolBytes` (logical playback spool writes). These are not total disk I/O measurements. This option cannot be combined with `--from-segment` or `--from-save`. It does not change desktop replay, recovery, or checkpoint creation.

To verify continuation from the simulator snapshot inside a pinned save, name that save separately with `--from-save`:

```powershell
& $verify inspect-marker '.\case\session' --checkpoint $laterCheckpointId --from-save '.\case\Start.save' --json
```

This mode requires a marker-bound single-player Explore save at a retained handoff. Its marker must be the last committed record of the predecessor, at the same recorded update position as the successor baseline. A matching clock alone is not enough. The verifier checks the starting save against the successor snapshot, restores the save's simulator state, and uses the successor for journal-only state. It rejects mismatches rather than falling back to origin replay. Use the original profile settings and content. This is a same-version verification path, not standalone replay from arbitrary saves, and cannot be combined with `--from-segment`.

The disposable verifier fixtures capture the save, marker, and handoff at one updater boundary. Even a paused update can record a zero-duration step, so an ordinary desktop save is not evidence that an existing handoff shares its boundary. Normal play does not offer a manual handoff.

Successful inspection exits with `0`. In `fts-verify/marker-v1` JSON, `actual` reports:

| Field | Meaning |
| --- | --- |
| `checkpointId`, `clock` | Committed marker ID and simulation clock in seconds. |
| `gameTime` | Elapsed game clock in seconds used by native timers. |
| `brake` | Player locomotive's train-brake controller value, not pressure or a percentage. |
| `speedMetersPerSecond` | Signed player train speed in metres per second. |
| `tileX`, `tileZ`, `x`, `y`, `z` | Train-front position in MSTS coordinates: tile indices, horizontal offsets from the tile centre, and elevation. The offsets and elevation are in metres. |
| `brakePipePsi` | Brake-pipe pressure at the player locomotive, in PSI. |
| `tcsEmergencyBraking` | Whether the train-brake controller has an emergency demand from the train control system. |
| `vigilance` | Built-in vigilance phase, published outputs, and signed timer offsets in seconds. It is `null` when no built-in state is available; an individual timer offset is `null` when stopped. |

The newer measurement fields are additive; older builds may omit them. Non-finite speed, coordinate, or pressure readings are reported as `null`. A missing or uncommitted marker exits with `3` and reports no replay state. New Explore journals reproduce the recorded native update durations; older journals use clock-driven playback. Use a profile with the original effective external-vigilance setting. These observations are not a full simulator-state comparison, and the marker does not replace the standalone save. `verify-journal --margin 0` still uses the exclusive recovery cutoff.

## Read automation results

Use `--json` on verification calls to get one versioned result on stdout. Read the process exit code (`$LASTEXITCODE` in PowerShell), and parse the JSON when you need the measurements or diagnostics. Do not parse the human-readable `message` for decisions.

| Exit code | JSON `outcome` | Meaning |
| --- | --- | --- |
| `0` | `passed` / `inspected` | Measurements match expectations, or inspection completed without a comparison. |
| `1` | `mismatch` | Verification ran, but at least one expectation did not match. |
| `2` | `invalid-arguments` | Command-line arguments could not be parsed or validated. |
| `3` | `error` | The verifier reported an input, setup, or replay failure. |

The result includes `schema`, `command`, `outcome`, `exitCode`, `actual`, `expected`, and `message`. The schema IDs are `fts-verify/save-v1`, `fts-verify/journal-v1`, `fts-verify/marker-v1`, and `fts-verify/cli-v1` (argument errors). `actual` and `expected` can be null when values are unavailable. Help and version output are not verification results.

Journal results also include a `diagnostics` object. `marginSeconds` is the effective margin in simulation seconds, including the inspection default when no margin is supplied. It's reported even when a valid invocation subsequently fails to recover the input. `mismatchedFields` lists failures in `cutoffClock`, `brake`, `tornTail`, `weatherFidelity`, `adhesionFidelity`, `slipperyTrackFidelity`, `commandFidelity` order. It is `[]` for a match and `null` for inspection or a reported recovery error, where no comparison ran. For example, a brake-only mismatch (exit `1`) includes:

```json
{"diagnostics":{"marginSeconds":0.125,"mismatchedFields":["brake"]}}
```

Marker and recovery results can include a top-level `weatherLimitationClock`, in simulation seconds. It identifies the first unrecorded weather effect actually encountered while reconstructing the requested range, not a journal integrity failure. Inspection can still reach the marker or cutoff and return `inspected`. Strict `verify-journal` returns `mismatch` with `weatherFidelity` even if all the requested measurements matched. Events after a marker or at the exclusive Recover cutoff do not affect that result.

`adhesionLimitationClock` identifies the first replayed control that enabled advanced adhesion physics in the reconstructed range. The control was applied, but randomized adhesion and resulting wheel slip or motion may differ. Inspection can still reach the boundary; strict `verify-journal` reports `adhesionFidelity` as a mismatch. The same marker and exclusive cutoff rules apply.

`commandLimitationClock` identifies the first omitted command notice encountered in marker replay or recovery. Inspection can continue past it. Strict `verify-journal` reports `commandFidelity` even when the requested measurements match. A notice after the selected marker or at the exclusive recovery cutoff does not affect the result.

`slipperyTrackLimitationClock` identifies the first native update in the reconstructed range that generated a slippery-track spot without a recorded outcome. Inspection can still reach its boundary; strict `verify-journal` reports `slipperyTrackFidelity` even when its measured values match. This does not indicate damaged history. A missing required outcome in history that declares capture support is instead a replay error.

Read the fields your script needs and ignore unknown fields. `diagnostics` is an additive field in `journal-v1`; older builds may omit it. Save comparison and command-line argument errors do not include it. The diagnostics do not identify the selected segment or committed horizon.

## Run the local smoke test

After building `Source\FreeTrainSimulator.slnx`, the subprocess cases run automatically in local Test Explorer and `dotnet test` runs that include them. They use the verifier from the same build configuration as the test assembly. To run just the two recovery smoke cases after a Debug solution build, use this command from the repository root:

```powershell
dotnet test .\Source\Test\Tests.FreeTrainSimulator\Tests.FreeTrainSimulator.csproj --no-build --filter 'FullyQualifiedName~SimulatorVerifierRecoversDisposableJournalInFreshProcessesAsync'
```

Expect two passed cases. If you want to use a different compatible build, set `FTS_VERIFIER_EXECUTABLE` to its executable path. The tests fail with the expected path if the local verifier is missing, rather than silently skipping.

To include the separate moving-vigilance marker, Activity traffic warning, and legacy slippery-track cases, use the same command with the filter `'FullyQualifiedName~SimulatorVerifier'` (six cases in total).

CI skips the subprocess cases even when the verifier is available; the in-process recovery tests still run there. The smoke creates disposable synthetic content, profiles, and artifacts without using the real user store. It verifies recovery both after and exactly at a segment handoff. At the handoff, inputs at the cutoff clock must not take effect. The throttle case also drives the train and compares the marker clock, speed, front position, brake controller, and brake-pipe pressure with uninterrupted live measurements in separate verifier processes, starting from the origin and from the retained successor. It also checks brake-only and multiple mismatches, default and explicit inspection margins, a torn tail, reported errors, and save comparison. No installed routes are needed.

**What still needs desktop validation:** Run ActivityRunner with representative installed content to check the viewer, desktop recording and recovery wiring, the torn-tail warning, and the handoff back to live controls. **Menu > Test Activities** still launches ActivityRunner; SimulatorVerifier does not replace that path.
