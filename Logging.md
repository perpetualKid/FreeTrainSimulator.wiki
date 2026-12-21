# Logging

## Find the log for a run

Development builds with session logging give Menu, the simulator (ActivityRunner), and Toolbox their own folder each time they start. In Menu, use the log-folder button next to the [[Profiles]] controls to open `Sessions` in Explorer. By default this is `%APPDATA%\Free Train Simulator\Sessions`. If `FTS_USER_DATA_FOLDER` is set, look in `Sessions` under that folder instead. The launcher only starts Menu; it does not create its own session.

![Log-folder button next to the Menu profile controls](./media/MenuOpenLogFolder.png)

1. If reporting a reproducible problem, enable **Logging** in Menu for the active profile before reproducing it. Profile settings filter routine output after they load; startup entries can appear before that.
2. Find the GUID-named folder for the affected launch. Open `session.log` and check its startup entry for the application and build version. A managed fatal error can also produce `crash.txt`, even when routine logging is off. If the crash report cannot be written in the session folder, FTS tries `%TEMP%\FreeTrainSimulator\<session-id>`.
3. When reporting the problem, include the build version, what you were doing, and the relevant `session.log` or `crash.txt`. Review both for personal paths and content names before sharing.

## Read structured logs

The `ILogger` session log in current development source is human-readable UTF-8 text, not JSON. Entries show a UTC timestamp, severity, and category. They also show a supplied event ID or name, active scopes (such as the content folder and route), the message, and exception details when present. Older code using `System.Diagnostics.Trace` appears in the same file under `LegacyTrace`. See [[Migrating diagnostics to ILogger|Code-Development#migrating-diagnostics-to-ilogger]] for contributor guidance.

## Keep recovery recordings

If ActivityRunner records a journal, it stores the baseline and journal files alongside the log. A folder containing only diagnostics is not a **Recover** entry. **Recover** and **Exact Continue** start a new runtime session without changing the source recording. Keep the entire original folder if you still need its recovery or journal-backed replay. See [[Game saves and recovery|Content-Storage#game-saves-and-manual-replay]] for the restore options.

## Legacy logs and filename templates

Older builds may write to the desktop or to `%APPDATA%\Free Train Simulator\Logs`, depending on the version and settings. They can replace the previous log when starting a new run with the same filename. The legacy `LogFileName` setting supports `{application}`, `{product}`, `{version}`, `{date}`, and `{time}`, with invalid filename characters replaced by underscores.

These path and filename settings do not move or rename `session.log`. Some specialized outputs still use them, such as the combined activity test log.
