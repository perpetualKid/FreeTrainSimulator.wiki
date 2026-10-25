# Sound assets (`.sms`, `.wav`, and `.ws`)

MSTS sound content separates sound-management definitions (`.sms`) from audio payloads (`.wav`). Route and world placement can add a third layer: world-sound files (`.ws`) and sound-region records connect sound sources to route locations. These are related files, not alternate encodings of one format.

Sound-management files commonly occur in `SOUND/`, `ROUTES/<route>/SOUND/`, and vehicle `TRAINSET/<vehicle-folder>/SOUND/` directories. World-sound files are associated with route world content. WAV filenames are normally resolved relative to the sound definition and its owning content roots. Route definitions can select default signal, crossing, and facility SMS files; track types can select track-sound definitions.

The schema below combines observed route content, FTS/Open Rails parser and runtime evidence, and TSRE5 editor evidence. FTS and Open Rails share parser ancestry and count as one derived lineage. TSRE5 independently corroborates `.ws` object serialization and sound-region editing, but neither editor lineage establishes original MSTS runtime behavior. Trigger numbering, WAV strictness, loop guarantees, and default behavior therefore remain partly unresolved. Numeric trigger, timing, distance, volume, and default states follow [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].

**On this page**

- **Sound definitions:** [Serialization and locations](#serialization-and-locations) · [SMS structure](#sms-structure) · [Streams and triggers](#streams-and-triggers) · [Playback commands](#playback-commands)
- **Audio and placement:** [WAV payloads](#wav-payloads) · [World-sound files](#world-sound-files) · [References and lookup](#references-and-lookup)
- **Preservation:** [Implementation boundaries](#implementation-boundaries) · [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization and locations

`.sms` and `.ws` files use the Kuju/SIMISA structured-file family. Text variants are commonly Unicode STF; structured-binary and compressed envelopes may also occur. Detect the envelope and encoding from bytes rather than infer them from the extension.

A conceptual content layout is:

```text
<content root>/
|-- SOUND/                         shared SMS and WAV assets
|-- GLOBAL/
|   `-- ...
|-- ROUTES/<route>/
|   |-- SOUND/                     route SMS and WAV assets
|   |-- ENVFILES/                  environment-specific content
|   |-- WORLD/                     world files and associated .ws content
|   |-- <route>.trk                default SMS references
|   `-- ttype.dat                  track sound definitions
`-- TRAINS/TRAINSET/<vehicle>/
    `-- SOUND/                     vehicle and cab SMS/WAV assets
```

`.wav` files are RIFF/WAVE containers rather than STF blocks. Their audio payload and RIFF chunks must be parsed independently from the `.sms` reference that selects them.

## SMS structure

The sound-management root is conventionally `Tr_SMS`. A simplified structural outline is:

```text
Tr_SMS (
    ScalabilityGroup (
        DetailLevel ( level )
        Activation ( camera-mode )
        Streams ( count
            Stream (
                Priority ( value )
                Volume ( value )
                VolumeCurve ( ... )
                FrequencyCurve ( ... )
                Triggers ( count
                    trigger-record
                    ...
                )
            )
        )
    )
)
```

The exact token spelling, optionality, and count rules vary across implementations and files. Preserve stream order, declared counts, curves, trigger records, unknown children, and absent-versus-explicit values.

A `ScalabilityGroup` generally represents one sound-quality/detail choice. A `Stream` groups playback behavior and has a priority, volume controls, optional curves, and one or more triggers. Runtime selection by sound-quality settings is derived implementation evidence, not proof of the original MSTS selection algorithm.

## Streams and triggers

The examined implementations expose several trigger families:

| Trigger family | Working role | Evidence status |
| --- | --- | --- |
| `Discrete_Trigger` | Responds to a numbered simulation event, such as horn, throttle, or brake activity | Event names and numbering are implementation-derived; the complete original MSTS set is unresolved. |
| `Distance_Travelled_Trigger` | Activates based on distance or proximity ranges and volume ranges | FTS/Open Rails parser/runtime evidence; exact units and edge behavior need testing. |
| `Random_Trigger` | Schedules playback at a randomized delay and/or volume | Derived implementation evidence; timing defaults remain open. |
| `Variable_Trigger` | Responds to a vehicle or simulation variable through a range or curve | Variable inventory differs by implementation; Open Rails additions must remain separate. |
| `Initial_Trigger` | Activates when a stream or sound source starts | Parser evidence; original activation timing requires confirmation. |

Do not rewrite a raw trigger number into a symbolic event name. Open Rails adds trigger values and variable meanings beyond the original MSTS set. A number accepted by FTS or Open Rails is not, by itself, evidence that MSTS accepted or used it.

## Playback commands

Trigger records contain sound commands and file selections. Common implementation-level commands include:

| Command | Working role | Preservation note |
| --- | --- | --- |
| `PlayOneShot` | Play a file once | Preserve file-list order and selection method. |
| `StartLoop` | Start a continuing loop | Release behavior depends on paired commands and audio data. |
| `StartLoopRelease` | Start looped playback with an intro/release sequence | Exact cue-point and release semantics remain partly inferred. |
| `ReleaseLoopRelease` | Release an active loop | Do not synthesize it when absent. |
| `ReleaseLoopReleaseWithJump` | Release using a jump/reposition behavior | Exact target and compatibility are unresolved. |
| `SetStreamVolume` | Change the current stream volume | Preserve raw numeric values and curve context. |
| `EnableTrigger` / `DisableTrigger` | Change trigger activation state | Order can affect runtime state; retain it. |

WAV cue points may be used by implementations to identify loop boundaries. This relationship should be treated as derived behavior until original MSTS playback tests establish which cue chunks and release rules it honors.

## WAV payloads

WAV files use the RIFF/WAVE container. The usual audio payload is PCM, with the format and sample data described by `fmt ` and `data` chunks. FTS/Open Rails loaders also recognize WAVEFORMATEXTENSIBLE in their supported runtime path. These implementation capabilities do not establish the complete codec set accepted by original MSTS.

Observed and implementation-supported variants include:

| Property | Working coverage | Status |
| --- | --- | --- |
| Channels | Mono and stereo are common; extended channel layouts may be recognized by newer runtimes | Mono/stereo are legacy-content evidence; multichannel support is implementation-dependent. |
| Sample format | 8-bit, 16-bit, 24-bit, and 32-bit PCM appear in decoder support | The prevalence and original MSTS support of each depth remain unverified. |
| Sample rate | 11025, 22050, 44100, and 48000 Hz occur in content or decoder support | No complete original rate requirement is established. |
| Compression | DXT is unrelated to WAV; compressed audio codecs such as ADPCM are not established for core MSTS use | Preserve unsupported or unusual formats for diagnosis rather than transcoding silently. |
| Cue points | Optional RIFF `cue ` data can provide positions used for looping by implementations | Exact MSTS loop interpretation remains unresolved. |

A mono WAV marked with an SMS `Stereo()` instruction is treated as a special playback case by FTS/Open Rails. The behavior is useful compatibility evidence, but the original MSTS handling and the precise speed/channel semantics should be tested separately.

## World-sound files

The `.ws` file is a separate world-sound schema, not a binary or alternate form of a `.w` world tile. Its root is commonly represented as `Tr_WorldSoundFile` or `Tr_Worldsoundfile`, depending on source spelling and implementation token naming.

A common observed structure is:

```text
Tr_Worldsoundfile (
    Soundsource (
        FileName ( sound.sms )
        Position ( x y z )
        UiD ( id )
    )
    Soundregion (
        SoundregionTrackType ( track-type )
        SoundregionRoty ( rotation )
        TrItemId ( database-selector item-id )
        TrItemId ( database-selector item-id )
        UiD ( id )
        FileName ( region-shape.s )
        StaticFlags ( flags )
        Position ( x y z )
        QDirection ( x y z w )
        VDbId ( id )
    )
)
```

The labels `TrackItemSound`, `WorldSoundSource`, and `WorldSoundRegion` describe implementation model classes; the observed serialized child tokens are `Soundsource` and `Soundregion`. A `Soundsource` associates a position and a `UiD` with an SMS filename. A `Soundregion` carries a track-sound type, rotation, and one or more repeated `TrItemId` pairs. Observed route files also serialize ordinary world-object fields on `Soundregion`, including `UiD`, shape `FileName`, `StaticFlags`, `Position`, `QDirection`, and `VDbId`. Preserve original field order; the grammar above is illustrative, not canonical.

FTS/Open Rails' `WorldSoundFile` model reads a `.ws` root into sound-source and sound-region models. Its `WorldSoundSource` model retains `FileName` and `Position`, but not `UiD`; its `WorldSoundRegion` model retains track type, rotation, and track item indices, but not the shared world-object fields. TSRE5's independent editor treats these records as world objects and writes their UID and placement fields. These differences describe implementation coverage; retain the complete source blocks for lossless conversion.

One local community-route corpus provides an observed-content cross-check, not an MSTS conformance test. All 1,219 inspected `.ws` files used a UTF-16LE BOM, the `JINX0W0t` text signature, and a `Tr_Worldsoundfile` root. The set contained 17,559 `Soundsource` and 5,651 `Soundregion` records. Each sampled source had `Position`, `FileName`, and `UiD`; each sampled region had the sound-specific fields plus `UiD`, `FileName`, `StaticFlags`, `Position`, `QDirection`, and `VDbId`. Its 5,651 regions contained 15,408 `TrItemId` records: 1,004 regions had one link, and the others had two to seventeen. Every observed first selector value was `0`; this describes the corpus and does not establish every producer's legal selector or link cardinality.

World `.w` files can also contain `Soundregion` objects. Do not merge `.ws` source records with `.w` sound regions without retaining their original file and object identity. The TDB `SoundRegionItem` payload has its own schema and must remain distinct from both world representations.

TSRE5's editor places one item on a selected TDB vector node, then offers an expansion action that searches a rotated 60-unit segment around the world object for additional track intersections. It skips intersections closer than 0.5 units and additional positions on the initially selected vector node. These are editor-workflow thresholds, not `.ws` fields or verified MSTS tolerances. The coordinate unit interpretation and any original placement equivalent remain unconfirmed.

## References and lookup

SMS and WAV references, owner-relative candidates, and fallback results follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

```mermaid
flowchart LR
    VEHICLE[eng or wag] -->|sound reference| SMS[sound.sms]
    CAB[cvf or cab context] -->|internal sound reference| SMS
    TRK[route.trk defaults] -->|signal/crossing/facility SMS| SMS
    TTYPE[ttype.dat track type] -->|track sounds| SMS
    WORLD[world or .ws source] -->|sound source| SMS
    SMS -->|FILE selection| WAV[audio.wav]
    WORLD -->|sound-region links| TDB[TDB SoundRegionItem]
```

Common consumers and references include:

| Consumer | Reference or role | Lookup context |
| --- | --- | --- |
| `.eng` / `.wag` | Vehicle sound-management references | Vehicle folder and shared sound roots. |
| `.cvf` and cab context | Cab/internal sound references | Cab-view or vehicle sound directories. |
| Route `.trk` | `DefaultSignalSMS`, `DefaultCrossingSMS`, and facility defaults | Route and shared sound roots. |
| [[`ttype.dat`|MSTS-Track-Types]] | Ordered track-type labels and inside/outside SMS definitions | Route track-sound configuration; original lookup precedence remains unresolved. |
| World `.w` / `.ws` | Sound source filenames and sound regions | Route world and sound directories. |
| `.sms` | File commands selecting `.wav` payloads | Relative to the sound definition and content resolver. |

Preserve the raw filename and owning context. A basename can resolve differently in global, route, environment, vehicle, or cab directories. Missing SMS/WAV references should be reported while retaining the referring record.

## Implementation boundaries

FTS and Open Rails share parser ancestry for the sound-management and audio runtime portions. Their agreement is derived compatibility evidence, not independent confirmation. TSRE5 independently models sound-region placement and TDB links, but it does not establish the full SMS trigger grammar or original MSTS playback behavior.

Open Rails extensions include additional discrete triggers, variable triggers, route sound-selection fields, and runtime-specific sound behavior. Keep `ORTS*` records and trigger values in an extension layer. Do not present sound-quality selection, missing-file handling, WAV codec strictness, or cue-point release behavior as original MSTS requirements without controlled evidence.

The [[track-type catalog|MSTS-Track-Types]], TDB, and world pages document track-sound selection, sound-region fields, and cross-file ownership. This page intentionally keeps those catalog, track-item, and placed-object schemas separate from the audio and sound-management payloads.

## Validation checklist

- Detect the SIMISA envelope, text/binary representation, and encoding for `.sms` and `.ws` files.
- Validate roots, declared counts, stream order, trigger records, command order, and unknown children without normalizing them.
- Preserve raw discrete trigger numbers and distinguish base records from Open Rails extensions.
- Resolve every SMS-selected WAV using the owning content context while retaining the original filename.
- Parse RIFF chunks, `fmt ` data, `data` payloads, optional cue points, and trailing chunks without discarding unknown metadata.
- Keep container compression separate from audio codec and sample-surface properties.
- Validate `.ws` source positions and sound-region links without merging them into `.w` objects or TDB items.
- Retain missing, duplicate, empty, and explicitly defaulted records for round trips.
- Report unsupported codecs, malformed counts, missing files, and unresolved sound-region links without silently transcoding or deleting data.

## Open questions

- Confirm the original `Tr_SMS` grammar, required blocks, count semantics, and stream/trigger ordering.
- Verify discrete-trigger numbering and the original variable-trigger inventory.
- Establish `Activation`, `ScalabilityGroup`, priority, volume, and curve semantics in MSTS itself.
- Test missing SMS/WAV behavior, malformed blocks, unsupported codecs, and duplicate file references in MSTS and the Route Editor.
- Confirm original MSTS WAV codec, channel, bit-depth, sample-rate, and WAVEFORMATEXTENSIBLE support.
- Establish cue-point loop and release behavior, including `ReleaseLoopReleaseWithJump`.
- Confirm `.ws` coordinate units, UID scope, selector domain, and original relationship to `.w` sound-region objects.
- Resolve the first `TrItemSRData` value, sound-region link cardinality, and track-type/rotation invariants against original content or controlled experiments.
- Confirm original `ttype.dat` lookup precedence, count tolerance, label significance, and inside/outside listener behavior.

## Sources

- FTS [`SoundManagmentFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/SoundManagmentFile.cs), [`Sound.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/37131168a712a126d202cb0c5d30b8d4f9a6a497/Source/Orts.Formats/Msts/Models/Sound.cs), and [`WorldSoundFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/37131168a712a126d202cb0c5d30b8d4f9a6a497/Source/Orts.Formats/Msts/Files/WorldSoundFile.cs): derived SMS and world-sound parsing evidence.
- FTS [`SoundSource.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Sound/SoundSource.cs) and [`OpenAL.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/OpenAL.cs): derived runtime playback and WAV decoding evidence.
- Open Rails [`Sound.cs`](https://github.com/openrails/openrails/blob/master/Source/RunActivity/Viewer3D/Sound.cs): shared derived sound-runtime lineage.
- TSRE5 at commit [`af99c14`](https://github.com/GokuMK/TSRE5/tree/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf): [`SoundSourceObj.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/SoundSourceObj.cpp), [`SoundRegionObj.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/SoundRegionObj.cpp), [`Tile.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/Tile.cpp), [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TRitem.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TDB.cpp): independent world-sound editor and TDB-link evidence.
- [[World files (`.w`)|MSTS-World-Files]], [[Track database (`.tdb`)|MSTS-Track-Database]], [[Route definition (`.trk`)|MSTS-Route-Definition]], and [[Vehicles and cab views|MSTS-Vehicles-Rolling-Stock]]: sound-consuming schemas.
- [[Texture files (`.ace`)|MSTS-Texture-Files]] and [[Kuju structured file format|MSTS-Kuju-Format]]: related asset and serialization foundations.
