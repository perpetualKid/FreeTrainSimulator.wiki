# Code Development

## Prerequisites

- Build on Windows. The current [development branch](https://github.com/perpetualKid/FreeTrainSimulator/tree/development) targets `net10.0-windows`.
- Install a compatible [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0). Run `dotnet --version` from `Source` to check the SDK selected by [`global.json`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/global.json), which allows roll-forward to newer .NET 10 feature bands.
- For IDE builds, use [Visual Studio 2026](https://visualstudio.microsoft.com/vs/) with the **.NET desktop development** workload and an SDK version [supported by your Visual Studio installation](https://learn.microsoft.com/dotnet/core/porting/versioning-sdk-msbuild-vs). The command-line build uses the SDK without the IDE. [CI](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Build/AzureCloudBuild.yml) uses the `windows-2025-vs2026` image.

The SDK is for building from source. To run a downloaded package instead, see [[Windows runtime requirements|.NET-Framework]].

## Build from source

Open `Source\FreeTrainSimulator.slnx` in Visual Studio and choose **Build > Build Solution**, or run these commands from the source repository root in PowerShell:

```powershell
cd .\Source
dotnet tool restore
dotnet build .\FreeTrainSimulator.slnx
```

The local tool manifest includes the MonoGame effect compiler (`dotnet-mgfxc`), `nbgv`, and the gettext extractor. The project also invokes tool restore during package restore; the explicit command lets you check tool setup separately from the build.

## Simulator artifact verification

Use [[Simulator Verifier|Development-Simulator-Verifier]] to compare a save and replay or verify retained command-journal recovery. From the solution directory (`Source`), run `dotnet run --project .\SimulatorVerifier -- --help`. For automation, run the built `SimulatorVerifier.exe` directly. The guide covers machine-readable results and the opt-in subprocess smoke test. Use ActivityRunner for desktop validation.

## Migrating diagnostics to ILogger

Code in `FreeTrainSimulator.*` namespaces emits application diagnostics directly through `ILogger`. Resolve a category logger with `ApplicationSession.GetLogger(typeof(YourType))` and reuse it across the operation where practical. It returns a `NullLogger` when no application session is active, so libraries do not open logs of their own. `ContentModelConverter` and the import handlers are examples of scoped logging.

- Replace `Trace` calls with source-generated `[LoggerMessage]` methods. Preserve severity and use stable event IDs and named template fields instead of interpolating strings. Pass exceptions as exceptions so providers can include their details and stack traces.
- When a diagnostic needs expensive work such as reflection or a hardware query, compute it under an `IsEnabled` check for that level. The generated method's check runs after its arguments have been evaluated.
- For recurring structured scopes, cache typed `LoggerMessage.DefineScope<T>` delegates instead of calling the formatted `BeginScope` extension. For parallel work, open a scope inside each iteration and dispose it after the awaited work. The coordinator uses a folder scope and a nested route scope. Handler loggers from the same session inherit active scopes even when their categories differ. Operations outside the coordinator might not have those scopes, so include file or model identifiers in the event itself. Check that events carry the correct scope rather than relying on their order in the file.
- Do not emit both a native event and a `Trace` event for the same diagnostic. The bridge remains for unmigrated code, including `Orts.*` parsers and simulator components. ActivityRunner counts both native diagnostics and bridged trace events for Test Activities, even when those events are filtered out of its per-launch log by the profile.
- Use `ApplicationSession.ConfigureChildProcess` for participating FTS tools started without shell execution, so they join the current shared session and record the parent launch number. The shared session ID, numbered launch, and simulator recovery run GUID identify different things.
- Use `ApplicationSession.GetRecoveryRunLocation` when starting or branching a recording. It supplies the run GUID and its parent folder together; recovery discovery and lease handling stay in the recovery layer.
- Keep debugger assertions and logging-infrastructure failure reporting independent of the session logger. A failed log sink must not try to log its own failure through that sink.

These are developer diagnostics, not user-facing text. They use the existing [[session log|Logging]]; the migration does not add a provider or a translation catalog.

## Legacy content checking

The former ContentChecker executable has been retired. Its parser checks and partial dependency traversal are preserved in `Orts.Formats.ContentChecking.ContentChecker.CheckFiles`. Callers supply file paths or recursive filename wildcard patterns, verbosity, an `AdditionType`, and a diagnostic `TextWriter`. The report distinguishes loaded, skipped, and failed files; parser acceptance is not a guarantee of content validity. Referenced/all-related traversal retains its existing limitations and is not a complete package validator.

ACE checks require a caller-owned MonoGame `GraphicsDevice`; WAV checks require a caller-supplied synchronous callback. Passing null for either capability explicitly reports the affected files as skipped. ActivityRunner preserves the WAV callback as `Orts.ActivityRunner.Viewer3D.Sound.WaveFileChecker.CheckFile`, using the existing `SoundPiece` load/dispose behavior. Its caller must initialize OpenAL on the calling thread. The formats library does not depend on ActivityRunner, create windows, or initialize audio.

The checker does not dispose the supplied writer or graphics device. Scans are serialized while capturing the legacy parsers' process-wide trace output, preserve existing host listeners, and remove their own listener on completion or failure. Unrelated trace events emitted during a scan may appear in its diagnostics. These are developer diagnostics; no new localized UI or translation catalog is introduced. Native-model validation and conversion remain separate; see [[Content storage|Content-Storage]].

## Wiki repository organization

Keep rendered wiki pages in the repository root for predictable GitHub Wiki page names, links, history, and web editing. Use the sidebar to express the reader-facing hierarchy rather than relying on page directories.

- Reserve unprefixed names for entry points and broad established pages such as `Home.md`, `News.md`, and `Profiles.md`.
- Give growing topic families a clear filename prefix, such as `MSTS-`, `News-`, or `Development-`.
- Keep every page basename unique across the repository so short internal page links remain unambiguous.
- Add each published page to `_Sidebar.md` under its reader-facing section.
- Write aliased GitHub Wiki links as `[[visible label|Page-Name]]`. The label comes first and the page target, with an optional `#section-anchor`, comes second.
- Give long technical pages a compact, curated **On this page** block near the introduction. Add only two to four durable category links beneath that page in `_Sidebar.md`; keep detailed subsection links on the page so global navigation does not become a second table of contents.
- Place images and other page assets under `media/<topic>/`; use stable relative paths and descriptive filenames.
- Place scripts, research workflow files, and agent support material under `.github/` rather than alongside published pages.
- Treat page renames or moves as migrations: update inbound links, sidebar entries, validators, and external references together.
