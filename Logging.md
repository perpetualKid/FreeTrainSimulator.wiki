# Logging

## Find the log for a run

In Menu, use the log-folder button next to the [[Profiles]] controls to open `Sessions` in Explorer. By default this is `%APPDATA%\Free Train Simulator\Sessions`. If `FTS_USER_DATA_FOLDER` is set, look in `Sessions` under that folder instead.

![Log-folder button next to the Menu profile controls](./media/MenuOpenLogFolder.png)

Each shared folder is named `<UTC-start>_<session-id>`, with a sortable timestamp such as `2026-12-21_06-11-42Z`. The first application starts the session, and participating tools launched from it share the folder. A tool started independently gets a new session. The thin launcher only starts Menu and creates no logs of its own.

Each launch reserves its own number across the session, producing files such as `menu-001.log`, `toolbox-002.log`, `toolbox-003.log`, and `activityrunner-004.log`. Numbers are padded to at least three digits (`999` is followed by `1000`).

1. If reporting a reproducible problem, enable **Logging** in Menu for the active profile before reproducing it. Profile settings filter routine output after they load; startup entries can appear before that.
2. Find the shared folder by its timestamp. Open the numbered log for the affected application and check its startup entry for the build version. A managed fatal error can also produce a matching report such as `activityrunner-004.crash.txt`, even when routine logging is off. If the crash report cannot be written in the session folder, FTS tries `%TEMP%\FreeTrainSimulator\<session-id>`.
3. When reporting the problem, include the build version, what you were doing, and the relevant log and crash report. Review the files for personal paths and content names before attaching them to a report in the [issue tracker](https://github.com/perpetualKid/FreeTrainSimulator/issues).

## Read structured logs

The `ILogger` session log in current development source is human-readable UTF-8 text, not JSON. Entries show a UTC timestamp, severity, and category. They also show a supplied event ID or name, active scopes (such as the content folder and route), the message, and exception details when present. Older code using `System.Diagnostics.Trace` appears in the same file under `LegacyTrace`. See [[Migrating diagnostics to ILogger|Code-Development#migrating-diagnostics-to-ilogger]] for contributor guidance.

Menu's Test Activities writes `TestingLog.txt` (combined diagnostics) and `TestingSummary.csv` (results) in the shared session folder, alongside each ActivityRunner launch's own log. Reopening Test Activities in the same session appends to those reports.

### Content import logging

Import uses the existing Menu session; it does not start a new one or pause normal logging. Messages from the import operation, including legacy parser traces, go only to the companion log (for example, `menu-001.content-import.log`). Unrelated Menu activity still goes to `menu-001.log` while import runs. The import scope ends when the operation completes, is canceled, or throws, so subsequent Menu messages go to the original log without reopening it.

The companion log uses the launch's logging level and is created alongside the normal log the first time import diagnostics are written. It stays open for reuse by later imports in the same launch. Discovery messages outside a folder are written immediately. Within a folder, parallel route workers share an in-memory buffer. The log normally shows one contiguous block per folder, in the order that folders finish. Routes within that block can interleave. Large folders can write several blocks when they reach the buffer limit.

A short source label such as `[RouteModelImportHandler (LogRouteRefreshMerge)]` or `[LegacyTrace]` follows the timestamp and severity, then the folder and route context when available, and the message. On completion, cancellation, or exception unwinding, the importer attempts to write the remaining buffered entries. A hard crash or power loss can lose entries still in memory. If the import throws back to Menu, the normal launch log can record the full exception even when the import file is unavailable, subject to the normal log level and file availability. Folder batches prevent interleaved writes from other folders; they are not crash-atomic transactions.

When activity import identifies a missing referenced traffic (`.trf`) or player service (`.srv`) file, it logs the activity and missing path in one warning and skips the activity. Other read failures can still include exception details.

## Keep recovery recordings

If ActivityRunner records a journal, it stores the baseline and journal files in a GUID-named run subfolder beneath the shared session. A folder containing only diagnostics is not a **Recover** entry. **Recover** and **Exact Continue** start a fresh run without changing the source recording. Keep the entire original folder if you still need its recovery or journal-backed replay. See [[Game saves and recovery|Content-Storage#game-saves-and-manual-replay]] for the restore options.

## Legacy logs and filename templates

Older builds may write to the desktop or to `%APPDATA%\Free Train Simulator\Logs`, depending on the version and settings. They can replace the previous log when starting a new run with the same filename. The legacy `LogFileName` setting supports `{application}`, `{product}`, `{version}`, `{date}`, and `{time}`, with invalid filename characters replaced by underscores.

The legacy filename template and profile log output directory do not control the numbered logs or the Test Activities reports.
