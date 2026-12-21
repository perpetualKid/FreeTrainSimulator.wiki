# News

This page is the active news feed. Keep recent updates here, and move older items into the yearly archive pages once the feed starts to grow.

## Current updates

### [2026-12-21] Development update: Toolbox, session recovery, and .NET 10

- **Toolbox replaces legacy TrackViewer.** Use [[Toolbox]] to inspect imported routes, create or repair native paths, and compare or combine saved paths. It does not write MSTS `.pat` files.
- **Diagnostics have a folder per launch.** Open `Sessions` from Menu to find `session.log` and, when available, `crash.txt`. Structured `ILogger` events and bridged legacy `Trace` messages share the text log. The latest source extends structured diagnostics across Menu, Toolbox, and shared services. See [[Logging]].
- **Recover a recorded run without an F2 save.** Under **Resume / Replay > Recovery (preview)**, **Recover** reconstructs the run from committed journal history, stopping shortly before the last valid commit. **Exact Continue** uses an eligible Explore run's clean-quit snapshot. Neither replaces **F2 / Resume**. See [[Game saves and recovery|Content-Storage#choose-how-to-return-to-a-run]].
- **Build with .NET 10 and Visual Studio 2026.** Contributors need the SDK; Windows players need the Desktop Runtime that matches their package. See [[Code Development|Code-Development]] and [[runtime requirements|.NET-Framework]].

This update covers the `2.1` development line, not all downloads on [GitHub Releases](https://github.com/perpetualKid/FreeTrainSimulator/releases). At the time of this update, the Developer Builds feed points to [a build of `4a83758b0`](https://github.com/perpetualKid/FreeTrainSimulator/commit/4a83758b0), which includes Toolbox without legacy TrackViewer, session folders, and journal recovery. The [latest structured logging changes](https://github.com/perpetualKid/FreeTrainSimulator/commit/b786b9577) are newer than that package. Check your installed version and [update channel](https://github.com/perpetualKid/FreeTrainSimulator#download) if the controls or log fields differ.

### [2025-01-28] Configuration Profiles

Announced just a short while ago, the implementation of configuration profiles is now completed and available in developer update channel, a new pre-release version will be provided shortly.  
All settings, typically configured as part of the Menu application and the various Option pages there, are now stored as part of a configuration profile, where different profiles could be created and configured independently from each other, as well existing profiles be cloned.

[[Read more...|Profiles]]

### [2025-01-08] Setting Profiles and new Content storage formats

What started as an effort to bring editing capabilities for Train-Paths to the toolbox, looks like ending up in a larger refactoring of some fundamentals of FreeTrainSimulator and underlying content file formats and internal storage options.

[[Read more...|Content-Storage]]

### [2024-06-22] New GameSave Format

A new format is adapted internally both to store game state such as for Save States, but also used for online multiplayer games. This ensure better, type-safe handling in save and restore (or send and receive for multiplayer), and should allow for perpetually valid save states going forward.
Since implementation affected large areas of the source code, some minor inconsistencies may still occur which will need to be resolved over time.

The new state format should also pave the path to disect Dispatcher Viewer from the running Simulator (ActivityRunner), to have Dispatcher Viewer a standalone application which could connect to an online game, or the locally running simulator.

For current behavior, see [[save compatibility and replay|Content-Storage#resuming-replaying-and-sharing-saves]]. This earlier update describes the goals of the format change, not a guarantee that every older save can be opened.

## Archives

- [[News Archive 2023|News-Archive_2023]]
- [[News Archive 2022|News-Archive_2022]]
- [[News Archive 2021|News-Archive_2021]]
