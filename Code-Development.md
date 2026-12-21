# Prerequisites

* [Visual Studio 2022 (any edition)](https://visualstudio.microsoft.com/vs/)
* [.NET SDK 6](https://dotnet.microsoft.com/en-us/download/dotnet/thank-you/sdk-6.0.404-windows-x64-installer)

Before building the source for first time (or after some major version upgrades when announced here), you will need to restore dotnet tools such as the Monogame effect code compiler [mgfxc](https://docs.monogame.net/articles/tools/mgfxc.html).
Unfortunately as of now, dotnet build does not restore tools itself ([dotnet bugtracker](https://github.com/dotnet/sdk/issues/4241)).

Use a Powershell or Developer Commandline, change to the "Source" folder, and run `dotnet tool restore`

```ps
cd .\Source
dotnet tool restore
```

The outcome should look similar to this:

![image](https://user-images.githubusercontent.com/7158903/207694962-1079c5a6-0609-4b0c-970d-8f358f22a0eb.png)

Once done, you can build the source from Visual Studio (Build --> Rebuild Solution) or run `dotnet build` from command line.

![image](https://user-images.githubusercontent.com/7158903/207696960-891aef84-83a3-487a-a69f-a4935e38c9c5.png)

## Simulator artifact verification

Use [[Simulator Verifier|Development-Simulator-Verifier]] to compare a save and replay or verify retained command-journal recovery. From the solution directory (`Source`), run `dotnet run --project .\SimulatorVerifier -- --help`. For automation, run the built `SimulatorVerifier.exe` directly. The guide covers machine-readable results and the opt-in subprocess smoke test. Use ActivityRunner for desktop validation.

## Migrating diagnostics to ILogger

Code in `FreeTrainSimulator.*` namespaces emits application diagnostics directly through `ILogger`. Resolve a category logger with `ApplicationSession.GetLogger(typeof(YourType))` and reuse it across the operation where practical. It returns a `NullLogger` when no application session is active, so libraries do not open logs of their own. `ContentModelConverter` and the import handlers are examples of scoped logging.

- Replace `Trace` calls with source-generated `[LoggerMessage]` methods. Preserve severity and use stable event IDs and named template fields instead of interpolating strings. Pass exceptions as exceptions so providers can include their details and stack traces.
- For parallel work, open a scope inside each iteration and dispose it after the awaited work. The coordinator uses a folder scope and a nested route scope. Handler loggers from the same session inherit active scopes even when their categories differ. Operations outside the coordinator might not have those scopes, so include file or model identifiers in the event itself. Check that events carry the correct scope rather than relying on their order in the file.
- Do not emit both a native event and a `Trace` event for the same diagnostic. The bridge remains for unmigrated code, including `Orts.*` parsers and simulator components. ActivityRunner counts both native diagnostics and bridged trace events for Test Activities, even when those events are filtered out of `session.log` by the profile.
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
