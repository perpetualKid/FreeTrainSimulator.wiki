# Content Format

This page describes the FTS internal storage strategy. For preservation-oriented documentation of legacy MSTS content and formats, see [[MSTS Content|MSTS-Content]].

What started as an effort to bring editing capabilities for Train-Paths to the Toolbox, looks like ending up in a larger refactoring of some fundamentals of FreeTrainSimulator and underlying content file formats and internal storage options.

MSTS and OpenRails are using a proprietary content format (Kuju), and beyond the original editor tools from MSTS, there is limit support editing content files to create activities, train paths, consists etc.  
OpenRails has implemented a parser engine to load existing content, but no support to write or update content.  
With no/limited tool support available, content builders have often started to manually updating content files, leading to inconsistensies or variations in these content files, which are difficult parse correctly.

Further OpenRails-specific storage formats, such as binary SaveGame states, and the message format used for multiplayer messaging, are all different formats, require manual parsing (not using standard tools/libraries), and have been grown over time in a mixture of content and format, making it difficult to maintain parser backend over time.

As FreeTrainSimulator started an effort earlier to simplify the [SaveGame states](News#2024-06-22-new-gamesave-format), removing the annoying "Incompatible save state"-errors, and also testing an improved multiplayer-messaging protocol, these efforts led to the decision to leverage this same approach as core storage format for the Free Train Simulator.

As we have been looking to utilize other and open formats, including such as human-readable [json](https://en.wikipedia.org/wiki/JSON) to store edited content, but also internal items like settings or the GameSave state, a decision was made to use a raw .NET format at core, which could be transformed and exported to i.e. json, and/or import from other custom formats, including Kuju and the interim formats from OpenRails, as neccessary.  
Using raw .NET format allows to read objects pretty quickly in memory, avoiding extensive parsing (and content error handling), once data is available in this format. Storing (writing/updating) content data is almost as simple and fast as a memory dump of the specific objects, where also reading back avoids a lot of the surrounding syntax and schema from "human readable" formats including Kuju, Json or Xml, while using an standardized approach also allows to focus on content and data itself, not on parser and error handling.

## Goals

Providing new storage format has multiple goals in focus:

- Minimize and remove usage of custom parsers and their related code, from common usage paths. Currently, there are different implementations to read content files, spread across the code base. Ideally with new standardized format, all handling and code to read or write, is separated, and ideally not even managed and maintained as part of FreeTrainSimulator, but using standard libraries.
- Instead of parsing the same content (and content errors) again and again, read and convert them once into the new format.
- Unifying data persistance and implementations, also for messaging protocals like multiplayer gaming, and SaveGame state.
- Enabling editor tools like Toolbox or other potential Activity Editors, to save (write/update) content changes, through standardized set of interfaces/library, instead of implementing custom approaches for every content type, or even manually editing files.
- Providing backward compatibility through one-way import capabilitities for existing content.

### Non-Goals

- Backward compatibility for new features. Using a new internal format, will not overcome the existing limitations to create/update MSTS-style content.
- Backward compatibility with older platforms, both OS or .NET framework.

## Adoption

The typical approach for existing route and car content is to use existing MSTS/OR format parser to read content, and load into FreeTrainSimulator contentn format, which than will be stored separately. Existing content will not be changed or updated in any way, and is read only.

For other storage types, such as settings or gamesave states, only limit upgrade capabilities will be implemented, in most cases old structures will no longer be used while new formats are introduced.

## Profile and Settings Store

One of the first implementations leveraging the new storage format, are the new Configuration and Settings [[Profiles|Profiles]], which allow to have multiple parallel profiles each with independent configuration and setting options. Each profile and related settings are stored in individual files in their respective folders, where they could also be exported or moved to other environments if desired.

![Profiles Header in Menu application](./media/MenuProfilesSelection.png)

## Route Content Store

Barely visible at first glance, with first batch of changes and the introduction of [[user setting profiles|Profiles]], all content which is needed for the Menu application to allow users selecting routes and activities to play with, are now based on the new storage format.  

When starting the FreeTrainSimulator Menu application first time (from version 2.0.0-dev and newer), users will get a message to confirm the existing content. When confirming through "OK" on the Options-form, all existing content (routes, paths, activities, train cars etc) will be read, and corresponding data files cached in the user's application data folder (typically C:\Users\USERNAME\AppData\Roaming\Free Train Simulator). This process may take a little moment (indicated by a status progress bar), and is only neccessary once, or when a newer version of the FreeTrainSimulator is released.

Afterwards, the Menu application will no longer need to read any of the existing MSTS/OR content to show all avaiable content for selection, but read from FTS content store only.

![Profiles Header in Menu application](./media/ContentStorageUpgrade.png)

In future releases, not only the menu application, but also the game itself will be able to read and use the pre-parsed content.

## Game saves and manual replay

### Choose how to return to a run

Open **Resume / Replay** in Menu. These options describe development builds with journal recovery; older downloads may not have **Recovery (preview)**.

| What you want to do | Choose | What you need |
| --- | --- | --- |
| Drive from a point you saved with **F2** | **Saves and replays > Resume** | A compatible `.save`. No replay file or journal is required. |
| Watch recorded driving | **Saves and replays > Replay from start** or **Replay from previous save** | An eligible journal or a supported manual replay. Not every action or simulation change can be reproduced. |
| Recover an interrupted run | **Recovery (preview) > Recover** | An eligible session with a compatible baseline and committed journal history. You do not need an F2 save. Recovery normally stops ten simulation seconds before the last valid commit, or at the starting baseline for a shorter run. |
| Return to where you deliberately quit | **Recovery (preview) > Exact Continue** | An eligible Explore or Explore in Activity Mode run with a verified clean-close snapshot, the original recording profile, and compatible content. Use **Quit** in the pause menu to create that snapshot; a crash or closing the window does not create it. |

Recording is enabled by default for eligible single-player runs. Check **F5** for recording status while driving and **Options > General > Enable recovery recording** for the profile setting. Timetable and multiplayer do not have journal recovery, and authored Activities with AI traffic can offer best-effort replay but not **Recover**. Keep using **F2** for points you want to resume explicitly. If a standalone save exists, you can try **Resume** even if **Recover** is unavailable.

### What gets stored, where, and when

Paths below are relative to the user-data folder: normally `%APPDATA%\Free Train Simulator` on Windows, or the folder set by `FTS_USER_DATA_FOLDER`. ActivityRunner keeps recorded runs beside their [[session logs|Logging]].

| When | Where | What is stored |
| --- | --- | --- |
| An eligible Explore recording starts | `0001.baseline` and `0001.journal` in `Sessions\<session-id>\` | The baseline captures the initial simulation state before live input. The journal records supported inputs and simulation updates in order. |
| While recording | The same `Sessions\<session-id>` folder | Updates are written in batches, normally after about **10 seconds of real time**, or sooner when **256 inputs** or **2,048 updates** are buffered. On Windows, the default is 32 committed batches per physical file; the next batch starts a `.journal.*.part` continuation. Neither a normal batch nor file rollover takes a new snapshot. |
| You press **F2** | `<name>.save` in the user-data root | The simulator captures the simulation and viewer state for **Resume**. When the journal can accept a save marker, it captures the marker at the same simulation boundary. Disk publication happens in the background. |
| The F2 snapshot is published | Same-name files beside the `.save` | The `.save` is available for **Resume** without waiting for the journal. An optional `.timeline` is published separately. With a committed marker, it stores the session ID, exact marker ID, and a hash of the snapshot (`FTSTL2`); otherwise it may identify only the session (`FTSTL1`). An optional `.replay` contains manual replay history. Neither file is required for **Resume**. |
| You choose **Quit** in the pause menu of an eligible recording | `continue.snapshot`, then `continue.closed`, in `Sessions\<session-id>` | After the simulation stops updating and the journal drains, the runner writes the final native simulator and viewer state. The clean-close record is written last and links that snapshot to the verified journal history. **Exact Continue** opens paused at this final state. A snapshot without a valid close record is not a Continue point. |
| The run is interrupted or cannot publish a clean close | `Sessions\<session-id>` | An interruption can lose unwritten progress. **Recover** normally opens paused **10 simulation seconds before the last valid commit**, or at the starting baseline for a shorter run. Taking control can start a separate recording without changing the original. |
| You export or import a save pack | Export: `Save Packs\<name>.savepack`. Import: the user-data root. | The ZIP contains the selected `.save` and eligible companions. If it includes a `.journalreplay`, that file carries the history needed to replay through the bound marker without the original recovery folder. |
| You **Delete** or **Undelete** a pinned save | `Save Trash\Root\<group-id>` or `Save Trash\Saves\<group-id>` | Delete moves the snapshot and known companions into a separate group. Undelete restores the original folder without overwriting existing files. The trash survives restart and does not contain crash-recovery journals. |

Menu also reads pinned saves directly in `Saves\`, but **F2 and pack import still write to the user-data root**. Same-name saves in the two folders are separate; each uses its own same-folder companions.

The opt-in `--interim-journal-checkpoints` pilot is separate from F2. For eligible recordings, it targets **five simulation minutes** between checkpoint opportunities and publishes a local `.journal.interim*` sidecar only after the matching batch commits. These files can speed up replay; they are not pinned saves or part of portable exports.

Release any held driving controls before choosing **Quit**; an unsupported state or stopped recording can prevent an **Exact Continue** point from being written. Your original run remains unchanged. If recovery recording is enabled, Continue attempts to start a new recording before live input. A failed Exact Continue does not switch to Recover automatically; choose **Recover** separately to use the rewind. Neither Continue artifact is included in a save pack. For direct launch, use `--continue "<session-folder>"`.

The Recovery tab does not delete or move sessions. There is no automatic purge or segment pruning. If you used an earlier preview build to move a session to `Recovery Trash`, this version leaves it there untouched. Use the earlier build to undelete it if you need its local replay or recovery history.

### Resuming, replaying, and sharing saves

A manual save writes a `.save` snapshot for **Resume**. When the recorded input history is complete and supported, ActivityRunner also writes a same-name `.replay` companion for **Replay from Start** or **Replay From Save**. The companion stores typed input records using MemoryPack; opening it validates the stored data without executing inputs. Some recorded inputs require replay from the start rather than from a checkpoint.

Manual replay no longer depends on `BinaryFormatter`, whose [built-in .NET implementation was removed starting with .NET 9](https://learn.microsoft.com/dotnet/core/compatibility/serialization/9.0/binaryformatter-removal). Older `.replay` files written with BinaryFormatter cannot be opened or converted by the current reader. You can still **Resume** a compatible `.save` without a usable replay companion. In single-player Explore, an eligible Resume can start a new journal at the restored snapshot. Later saves with durable markers can replay from that new recording's start, not from before the Resume. If no journal covers a later save and there is no usable legacy history to extend, that save remains resumable and exportable without replay.

Each native `.save` file starts with an `FTSSAVE` prefix containing a format version and the length of a bounded MemoryPack save header. The separate MemoryPack payload contains the state needed to restore. The runner captures the save header and payload together; Menu reads only the save header, so an unchecked save in the list is not proof that the payload or an exact replay binding is valid. Opening the save validates the payload. Menu skips unrecognized formats and unsupported versions rather than offering them for bulk removal. Headerless saves, including saves made with `v1.6.2`, are not migrated or listed; reopen them with a compatible older build. Importing a save pack does not convert the files.

Menu exports `.savepack` files (ZIP archives). A pack can carry a standalone `.save`, its manual `.replay`, and, for an eligible checkpoint, a `.timeline` link and `.journalreplay` companion containing journal history through that checkpoint. The journal companion does not require the original Recovery folder, but playback requires the original recording profile and compatible installed route and rolling-stock content. The pack does not include that content. You can resume a compatible save without either replay companion.

In **Saves and replays**, each action chooses its history separately:

| Action | Where you start | Which history is used |
| --- | --- | --- |
| Replay from start | Watch from the recording's origin, which can itself be a resumed save. | Imported journal companion first, then an eligible local journal, then manual `.replay`. |
| Replay from previous save | Watch from the previous save to the selected save. | A local Explore journal with candidate linked saves first; otherwise manual `.replay` if present. An imported journal alone does not provide a previous-save range. |
| Replay to checkpoint (Recovery tab) | Open paused at the selected marker, without watching the preceding drive. | Local journal. |
| Resume | Drive from the selected snapshot. | No replay history required. |

ActivityRunner checks the selected journal and resolves the actual predecessor in recording order. If validation fails (including when there is no earlier linked save), it reports the problem rather than silently switching to manual replay. Journal playback pauses at its destination marker; the pause-offset setting applies only to manual replay.

If both histories exist, right-click either replay button (or focus it and press **Shift+F10**) and select **Use manual replay for this save** to use the manual history instead. This is useful on the first linked save, where the journal has no earlier marker. Changing the selected row restores journal-first behavior.

For journal replay from a previous save, the simulator finds the nearest earlier linked save in committed journal order, reconstructs its simulation state before opening the viewer, and plays through the selected save's exact marker. The viewer uses its initial camera rather than restoring the earlier save's view, and pauses for takeover at the destination. Save modification times do not determine the range, and two saves at the same simulation time can still enclose recorded inputs. The launcher checks metadata and file availability only; if the selected save is the first in the recording, either binding is invalid, or the required history is incomplete, the journal replay cannot start.

**Saves and replays** lists the save timestamp, path, simulation time, tile, validity, and whether an activity evaluation was saved. When there are no saves for the selected route and scenario, the headers remain visible above an empty list. **Resume** and **Replay** are unavailable, but you can still import a save pack.

Hover over a save's timestamp to see its full filename. `Save Trash` is separate from the old `Deleted Saves` directory. If a save or companion already exists at the restore destination, the deleted group stays in the trash. Opening **Resume / Replay** retries interrupted moves that have no file conflicts.

The Save Packs dialog processes one import or export at a time. Re-export validates the installed journal companion rather than substituting local history. If checkpoint history cannot be included, the dialog asks whether to export without it. This keeps the standalone save and any manual replay. An export replaces the existing pack only after the new archive is complete. Import replaces complete files one at a time; if an import fails, files already imported are not rolled back.

Save packs are flat, single-disk ZIP archives (classic ZIP or ZIP64), limited to 64 entries, 2 GiB of total expanded data, and 2 GiB plus 16 MiB on disk. A pack must contain at least one `.save`. Packs with nested paths or duplicate filenames are rejected before any files are replaced. Import checks each extracted file against its declared length and ZIP checksum before publishing it. A later payload failure does not roll back files already installed. Only snapshots and recognized companions with a matching snapshot in the pack are installed: `.replay`, `.timeline`, `.journalreplay`, `.png`, and `.txt`. Unrelated files are ignored.

## Developer Notes

`FreeTrainSimulator.Models.SaveState` owns native save-file framing, save-pack import/export, timeline-link discovery, and the persisted snapshot models. Runtime capture and restore contracts and their collection helpers live in `FreeTrainSimulator.Common.Snapshots`; runtime owners control object construction, identity, and restore order. Content import and conversion remain in `FreeTrainSimulator.Models.Imported`. Filename suffixes are defined centrally in `FreeTrainSimulator.Common.FileNameExtensions`.

`ISaveStateApi<T>` pairs capture with restore into an existing runtime instance. A collection can use `ISaveStateRestoreApi<TSaveState, TRuntime>` when it needs a custom factory to allocate those instances. Immutable runtime values such as `TrackTraveller` capture directly and reconstruct through their own factory instead of implementing an in-place restore method.

The new data storage format is balancing between performance and flexiblity. While new fields could be added to existing entities, in code these must be added after existing fields/properties, otherwise it will break reading existing content.  
For more details, please read about [MemoryPack](https://github.com/Cysharp/MemoryPack).

### Native route infrastructure cache identity

Native track, track-section, and signal-configuration models are children of a route. Their in-memory task caches use the complete child hierarchy, `route.Hierarchy(route.Id)`, rather than the route ID alone. Native readers and import-side task publishers use this same key, with the existing ordinal case-insensitive comparison, so routes with the same ID in different owning content folders do not share infrastructure data.

Cache identity is separate from persistence: file resolution still receives the original route ID and its parent route. The existing `.tmodel`, `.tsection`, and `.sigcfg` filenames, save-file extension, serialized layout, and one-way import boundary are unchanged; no content migration is required.

### Built-in train-brake checkpoints

Native controller snapshots append a bounded `TrainBrakeCapture` extension: an optional active start, current progress or inactive handle state, and the latest completion. Progress is sampled at checkpoints, not accumulated every update. Observation headers and concrete motion payloads are separate version-tolerant MemoryPack objects; they are passive data, not commands.

Built-in MSTS train-brake restoration preserves current/intermediate value, notch, movement direction, nullable target, and decrease-to-zero mode. Native train loading rebuilds the controller before reapplying the captured handle state, without repeating Start. The outer controller uses version-tolerant sequential MemoryPack encoding, like other native snapshot DTOs. Within that encoding, an omitted capture extension restores inactive movement.

This is handle continuation only, not complete pressure-script determinism or custom-script recovery. Active replay-origin motion retains input ownership after the command queue ends, or after checkpoint restoration; live simulation input stops that motion before applying the new input.

### Recovery journal

Recording starts automatically for eligible new single-player **Explore**, **Explore in Activity Mode**, and **Authored Activity** runs, and eligible Explore Resume. Explore Resume starts a separate history at the restored snapshot without changing the original recording. To opt out for a profile, clear **Enable recovery recording** under **Options → General** in Menu. Timetable, multiplayer, and manual Replay do not start recording. **F5** shows recording status. Routine startup and rollover need no action or confirmation; control messages warn if recording cannot start, stops unexpectedly, or approaches a history limit. With logging enabled, search the ActivityRunner log for `Recovery recording stopped early` to find the journal file, session ID, first stop reason, and last acknowledged simulation clock. When known, the log also includes `command=`. If recording stops, recovery uses only valid committed progress, not later driving.

**Authored Activity journals:** No launch switch is needed. Turn off Activity and weather randomization in the recording and playback profiles. Journaling excludes Activities with passenger tasks, temporary speed posts, weather-changing events, external Activity includes, or an Open Rails Activity settings override. A linked F2 save supports local **Replay from Start** in the recording profile. With AI traffic, replay warns that it is best effort: AI decisions are not recorded, and traffic or signals may differ. These runs do not offer journal-backed crash **Recover**. Eligible no-traffic runs retain the ten-second rewind and independent recording after Recover takeover. If an authored message is pending at the cutoff, its **Resume** button takes control and acknowledges it; its timer cannot dismiss it before takeover. Regular F2 saves still **Resume** without a journal, and legacy replay is unchanged. Generated system popups, journal-backed Previous Save and portable replay, Exact Continue, successor snapshots, and interim snapshots remain outside this scope.

In plain single-player **Explore** without a weather script, the journal records the weather values actually applied, including wind, fog, precipitation and cloud cover. Journal playback uses those values instead of generating fresh weather. Taking control preserves the weather at that point, then starts a new live gust sequence. A replay marker identifies the recorded point in the drive, not a guarantee of identical simulation state. This weather coverage does not extend to Explore in Activity Mode, authored Activities, Timetable or multiplayer.

CommandLog owns one ordered journal for the session, not one per control family. Before live input, ActivityRunner writes `0001.baseline` and `0001.journal` alongside `session.log` under `%APPDATA%\Free Train Simulator\Sessions\<session-id>`. Recovery validates the pair before restoring into a fresh simulator. This is separate from the active-hold `.recovery` checkpoint and from manual game saves. At a simulation boundary, the recorder hands off one batch after about ten seconds of monotonic elapsed time, 256 buffered inputs, or 2,048 buffered updates. Native updates with zero elapsed time can still change state, so they are retained and can consume history space during a long pause. Periodic commits do not take full snapshots or wait for writes on the simulation thread.

The live and frozen buffers share a limit of 1,024 accepted inputs, with at most one serialized frame retained for retry. A failed write cycle retries the same batch once; three consecutive failed cycles stop recording. Unsupported commands and detected timeline or target changes also stop recording. Retained Explore journals can record accepted signal-permission and reset requests in both directions on built-in signalling routes. Permission requests with a downstream facing signal outside the supported scope, scripted signalling, and unsupported authority states still stop recording on acceptance; rejected requests do not. Signal checkpoints validate the generated route graph and preserve routed ownership and signal update timing without changing the standalone save format. Invalidation and batch submission are ordered, including during shutdown: invalidation first prevents submission, while an already-submitted batch is joined. Unsubmitted inputs are discarded and reported as unacknowledged on shutdown. This count does not imply that all unacknowledged bytes are absent from the file.

Explore recovery records cylinder cocks, compound bypass (on compound engines), blowdown, adjacent shifts on engines with selectable gearing, manual firing mode, both injector on/off switches and flow handles, coal shoveling, AI fireman orders, blower adjustments, firing-rate key presses and releases, and adjustments to the cutoff, damper, and firebox door. This applies to the original single-car steam locomotive when stopped with the regulator closed, built-in train control, no overspeed monitor, and no mechanical stoker. An applicable action outside those conditions ends recovery recording. A bypass request on a non-compound engine, a shift past an end stop, or an injector switch request in automatic firing mode has no effect and does not end recording. Exact replay can reconstruct in-progress holds on the supported handles, but a new recovery baseline requires them to be released. Continuous ejector handles and the transient AI fireman reset indicator are not preserved by these journal inputs.

On Windows, new step-recording journals start a continuation file without taking a snapshot. Every build defaults to 32 committed batches per file. To test rollover faster, launch ActivityRunner with `--short-journal-rollover`, for example `ActivityRunner.exe --profile "Driver" --short-journal-rollover`. With the flag, rollover also follows a committed boundary after a file reaches 20 recorded inputs or 30 seconds of monotonic time. The flag applies only to the current launch and does not enable recording or change the profile. Keep the numbered `.journal.*.part` files with their root `.journal` and its `.baseline`, including when copying files for SimulatorVerifier. Recovery and exact replay validate the files in order; an interrupted publication does not invalidate the earlier committed prefix. The writer flushes the first commit to a temporary file in the same directory and acknowledges it only after renaming the file without overwrite. This does not guarantee that the final name survives an operating-system crash or power loss. Portable replay carries the required continuations through its bound marker, subject to separate archive size and file-count limits.

Retained step-recording journals have no cumulative batch, input, or update quota. The journal still needs enough disk space, and the writer limits its pending buffers. The limit of 16 baseline/journal pairs applies only to snapshot handoffs: a handoff beyond that limit is rejected without closing the current segment or preventing further physical rollover. Older clock-only and specialized brake-only replay paths keep their existing limits. If replay history does not fit in a portable pack, the standalone save remains resumable and can still be exported without replay history.

When you launch Recover or checkpoint replay, the simulator validates the required journal prefix and copies its frames to a private temporary file. Playback reads the copy in batches rather than holding all decoded events in memory. Long histories still take time to validate and require temporary disk space. Menu discovery uses advisory journal root timestamps and a bounded metadata lookup for older recordings. It does not enumerate the continuation chain or read its payloads.

**Replay history for new Explore runs:** After the journal starts successfully, it is the only source of new replay history. No launch switch is needed. If recording is disabled or cannot start, fresh Explore keeps legacy manual replay capture. Once the journal starts, a later stop does not create an incomplete manual `.replay`. Earlier linked saves remain replayable when their required history is intact; later saves without a committed marker can still be resumed and exported. Existing manual replay files remain readable, and a standalone Resume can still extend a usable legacy prefix.

Some uncommon operations, including moving a turntable or transfer table, can still stop journal recording. Later saves remain resumable but have no replay for that part of the run. If a route relies on table moves that legacy replay supports, you can opt out of recovery recording before starting a fresh run to retain that legacy replay path. A rejected stationary table press does not by itself end recording.

**Interim checkpoint experiment:** `--interim-journal-checkpoints` is a separate opt-in for eligible new Explore in Activity Mode runs. Plain Explore in the single-car diesel draw scope replays without the interim shortcut so native slippery-track draw checks are not skipped. Eligible journals can write a local checkpoint periodically or at a supported F2 boundary when the writer is available. Recover can start from the newest usable checkpoint strictly before its rewind cutoff; it still validates the journal history. These rotating checkpoints are not standalone saves, are not exported, and do not change Replay from Start. See [Simulator Verifier](Development-Simulator-Verifier#inspect-an-exact-save-marker) for the pilot's eligibility rules.

To open a recording, go to **Resume / Replay > Recovery (preview)** in Menu. You don't need to select the original profile or route or have a manual save. The list shows the original content folder, route, mode, path, consist, and the last journal write time, newest first. Use the content folder and route filters together to distinguish copies of the same route. Select a session to see its recording profile, start time, season, and weather. Recovery uses the recording profile if it still exists. If it is unknown or unavailable, Menu asks before using the current profile; different simulator settings may change the recovered run. The list skips locked recordings and sessions with unsupported baseline framing. It reads only framing and the bounded metadata in `0001.baseline`, not the simulator snapshot. Invalid optional metadata leaves the session selectable with unknown details; ActivityRunner still validates the snapshot checksum and journal before restoring.

When a selected run has linked manual saves, **Saved checkpoints** shows candidates in order of last file modification, newest first. To build this list, the launcher reads only the `.timeline` headers and save file metadata; it does not open the snapshots. **Resume saved checkpoint** loads and checks the selected snapshot using the current launcher profile. It does not read or rewind the journal. **Recover** is a separate action and can offer an older point, especially if recording stopped before a save. **Replay to checkpoint** is offered when the optional same-name `.timeline` names a marker and the original recording profile is available. At launch, the simulator checks that the link matches the save and that the required journal history is intact. If those checks pass and the content and settings are compatible, playback starts from the retained origin and stops paused at the exact marker with no safety rewind. Use the same train-brake or supported throttle controls as Recover to take over and, if enabled, start a separate recording. **Saves and replays** still opens compatible saves without a link or recovery folder.

The `FTSBASE4` baseline stores a length-prefixed MemoryPack header separately from the MemoryPack snapshot and its checksum. The header is capped at 8 KiB; successor baselines omit the display metadata. ActivityRunner skips the display metadata during restore. Baselines and active-hold checkpoints (`FTSREC02`) share the new native snapshot encoding. Earlier baseline and active-hold snapshot versions require a compatible build. New rollover-capable journals start with `FTSJROT1`: an older reader rejects the root even before the first rollover rather than replaying only the first file. Current readers also recognize unsigned roots.

Baselines also preserve the elapsed game clock used by native timers. For a supported tail-fitted end-of-train device, exact replay can reach a marker during an active test or with emergency engaged, but a new journal baseline requires the device to be settled with emergency released. The journal can also record mounting or removal on the original stopped Explore consist. Replaying a mount requires a unique device definition at the recorded relative path with unchanged bytes in the selected content folder.

ActivityRunner validates the baseline and journal and opens recovery paused ten simulation seconds before the last valid commit, or at the root baseline for a shorter recording. The developer option `--recover "<session-folder>"` uses the recording profile by default; add `--profile "<name>"` to choose an existing profile explicitly when the original is unknown or unavailable. Do not combine recovery with multiplayer or gameplay arguments. Use `--help` to see the startup options. Use a keyboard train-brake press or a supported throttle increase or decrease press to take control. When recording is enabled in the selected profile, takeover attempts to start a recording in a separate session folder. When recording is disabled, takeover continues without a new journal. The original session is unchanged either way. Rejected throttle presses and key releases alone leave recovery paused. The picker does not automatically resume crashes or delete old sessions. Uninstrumented state changes are not guaranteed to be detected. Manual saves remain separate.

Normal play does not require starting a new segment. The writer rolls over physical files automatically, and eligible recovery takeovers start a separate recording automatically. Existing journals with snapshot handoffs remain readable; keep their root and successor files together. Normal quit drains the current recording.

Journal inputs carry an on-disk family tag. Current builds still read the previous untagged brake-only input encoding, but older builds reject tagged inputs instead of interpreting them as brake data. Recoverable Explore recordings can mix built-in train brake inputs with analog percentage requests and keyboard increase, decrease, and Throttle to Zero inputs for the original locomotive's standalone throttle. Throttle to Zero records the start of the native movement, not an instantaneous zero. Analog requests require an idle throttle; handoff still requires a settled throttle. Recovery can pause during throttle movement; taking control stops that motion without recording a synthetic key release. A bounded cruise-equipped single-diesel path also records cab throttle and combined-handle traction, including a zero-force switch from Auto to Manual. That does not cover combined-handle braking, direct cruise input, or all controller shapes. Build ActivityRunner and SimulatorVerifier from the same checkout. The verifier can recover mixed recordings but does not yet report throttle.

Journal input tags and manual replay entry kinds use separate byte mappings; a shared payload type does not imply a shared on-disk ID. The journal file reader and writer convert between the stored byte and `JournalInputKind`; the payload codec takes and returns the enum.

The recovery journal and manual replay also capture discrete keyboard reverser steps on the original non-steam locomotive in single-player Explore. Opposite-direction presses step through neutral. Blocked presses and presses at the end position do not take over replay or stop recording. Non-steam cab and analog reverser inputs have separate eligibility rules; steam cutoff uses the stationary steam rules above.

The Explore journal records keyboard dynamic-brake edges on the original locomotive with a supported standalone continuous controller. It also supports standalone, fully notched keyboard controls on a single diesel with built-in train control and no overspeed monitor. Replay preserves the native engagement delay, smooth hold progress, and discrete notch changes as applicable. Notched key releases can acknowledge a vigilance warning even when the throttle prevents braking. Notched cab-drag input, blending, cruise control, and combined handles are outside this coverage. The dynamic-brake keys do not start recovery takeover. A new baseline needs the supported dynamic brake fully off: reducing it to the zero notch is not the same as turning it off. If recovery ends with it armed or applied, train-brake takeover can resume play but cannot start a new recording. An in-progress hold can block the optional manual `.replay` without blocking `.save`.

The Explore journal also records DP Brake, Increase, Decrease, and Idle for an asynchronous rear group in the supported separated diesel consist: two same-facing diesels with built-in automatic traction relays and legacy transmissions, separated by one passive single-pipe air-braked freight wagon. Lead traction, lead dynamic braking, and dynamic-brake intervention must be inactive. Exact replay can reach a marker during rear braking, but a new DP baseline still requires synchronized groups, idle controllers, and settled equipment. Taking over during independent rear braking continues live without a new journal; standalone Save remains available. Regrouping or selecting traction while in DP Brake mode is outside journal coverage; those commands still apply live.

Keyboard independent brake increase and decrease are recorded on the original locomotive when it has a built-in independent brake and no cruise control. Recovery can reconstruct the handle while a key is held; taking control stops that replay-owned motion. A new segment requires the independent brake to be idle and retains both its selected notch and intermediate position. An active hold prevents publishing the optional manual replay companion, not the `.save`. Cab, analog, and custom-script independent brake input are outside this coverage. A cab change that actually moves the built-in controller stops recording even if the move is below the legacy replay-command threshold.

New Explore journals also record wiper state, headlight requests, train sander state, non-steam cab lights, manual bell state, and fitted fast vacuum exhauster requests through the existing driving commands. These controls replay in order, even when several changes share a clock with a save marker.

Door commands record the resolved train side and requested open or closed position, not the cab-side key. Exact replay can stop during a door transition. Wait for the doors to settle before starting a successor or a new recording from a save; the standalone save remains independent of that restriction.

Explore recovery records alerter and manual horn press and release on the original locomotive. With external vigilance enabled, new recordings support the built-in monitor and require the original effective setting on playback. They preserve logical cab occupancy and native update durations, and a successor baseline preserves the built-in monitor's phase and timer deadlines. Arbitrary train-control scripts are not covered by this guarantee. Recovery can pause while either button is held; taking control releases the replay-owned hold. Release both buttons before starting a new segment.

The optional manual `.replay` also supports the same standalone throttle inputs in single-player Explore, independently of journal recording. A throttle press rejected at a limit or blocked by the dynamic brake, or a release while the throttle is idle, leaves replay running. An unfinished throttle movement can prevent publication of the replay companion without blocking the `.save`. Older builds cannot read a manual replay containing the new entry types and may not read saves written with the expanded train-control snapshot. Resume does not require a usable replay. ActivityRunner captures the manual snapshot and replay history together between updates, then writes them asynchronously.

To check the normal-quit drain, make a distinct brake change during an ordinary recording, let the simulation clock advance past it, then choose **Quit** in the pause menu. Look for `Command journal shutdown` with the session ID, `clean=True`, `explicit quit=True`, and `unacknowledged inputs=0`. The `final batch inputs` count excludes batches submitted before shutdown. A clean drain alone does not establish Exact Continue: check for both Continue artifacts and open the run with **Exact Continue**. To inspect the journal cutoff separately, run SimulatorVerifier with `--margin 0` and compare the raw brake position, not the HUD's notch-relative percentage.


### MemoryPack (Cysharp)

[MemoryPack at GitHub](https://github.com/Cysharp/MemoryPack)

### Structure
