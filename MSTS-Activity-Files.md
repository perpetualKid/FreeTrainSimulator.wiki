# Activity files (`.act`)

An MSTS activity defines a runnable scenario on one route. It combines route and timing metadata, the player service, optional AI traffic, activity events, and activity-specific objects or restrictions. Activity files normally reside in `ROUTES/<route>/ACTIVITIES/` and are loaded together with the route's `.trk`, track database, paths, services, traffic definitions, consists, and rolling stock.

The schema below is reconstructed from Open Rails and FTS format code, with TSRE5 providing an independent activity-editor implementation. These implementations establish a broad common structure, not a complete original MSTS specification. Open Rails extensions must remain separate from the original field set.

**On this page**

- **Structure:** [Serialization](#serialization) · [Header](#activity-header) · [Activity file block](#activity-file-block)
- **Integration:** [Player and AI services](#player-and-ai-services) · [Events and objects](#events-and-objects)
- **Events:** [Trigger records](#trigger-records) · [Action conditions and wagon references](#action-conditions-and-wagon-references) · [Outcomes and activation](#outcomes-and-activation) · [Extension boundaries](#event-extension-boundaries)
- **Placed content:** [Loose consists](#activity-objects-and-loose-consists) · [Speed zones](#restricted-speed-zones) · [Failed signals](#failed-signals) · [Platform passengers](#platform-passenger-overrides)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization

An activity uses Kuju/SIMISA structured serialization. A simplified text outline is:

```text
SIMISA...activity-signature...

Tr_Activity (
    Serial ( version )
    Tr_Activity_Header ( ... )
    Tr_Activity_File ( ... )
)
```

The exact signature, text encoding, and binary representation must be detected from the file rather than inferred from the `.act` extension. The root is conventionally one `Tr_Activity` block. Preserve unknown records, repeated records, field order, absent versus explicit values, and raw numeric tokens. See [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]] for the shared treatment of times, speeds, scales, and default states.

## Activity header

`Tr_Activity_Header` carries identity, presentation, initial conditions, and route-level references. The following records are supported by the examined implementations; their original MSTS requirements and units are not all established.

| Record | Working interpretation | Evidence status |
| --- | --- | --- |
| `RouteID` | Route identifier matched to the selected route | FTS/Open Rails and TSRE5 implementation evidence. |
| `Name` | Activity display name | Both implementation lineages. |
| `Description` | Activity description | Both implementation lineages; preserve text exactly. |
| `Briefing` | Player briefing text | Both implementation lineages. |
| `CompleteActivity` | Completion-state or activity-type flag | Present in implementations; exact original semantics unresolved. |
| `Type` / `Mode` | Activity classification and operating mode | Integer values are parsed by implementations; valid mappings require original-content or experimental confirmation. |
| `StartTime` | Start time as hour, minute, and second values | Implementation evidence; timezone and normalization behavior are unresolved. |
| `Season` / `Weather` | Initial environment selectors | Cross-references route environment choices; accepted values depend on the producer. |
| `PathID` | Player path identifier, normally resolving to a `.pat` file | Cross-file implementation evidence. |
| `StartingSpeed` | Initial player speed, interpreted as a speed by implementations | Unit and default require original-content confirmation. |
| `Duration` | Activity duration or end-time values | Implementations read a two-value time structure; exact semantics need testing. |
| `Difficulty` | Activity difficulty value | Parsed by implementations; scale and runtime effect remain uncertain. |
| `Animals` / `Workers` | World population or activity-scene counts | Implementation fields; original use and units are unresolved. |
| `FuelWater`, `FuelCoal`, `FuelDiesel`, `FuelWood`, `FuelSand` | Initial fuel or resource percentages/values | Implementation evidence; presence and semantics vary by vehicle and producer. |
| `Voltage` | Two-value electrical state/reference | The second value remains unresolved. |

Activity logical IDs, operation filenames, implied extensions, and resolution states follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

Open Rails adds header and activity options that are not evidence of original MSTS, including population-file references and AI level-crossing horn settings. Preserve such records under an explicit extension layer.

## Activity file block

`Tr_Activity_File` contains the executable scenario content:

| Record or group | Role |
| --- | --- |
| `Player_Service_Definition` | Identifies the player service and its embedded player timetable/path information. |
| `Traffic_Definition` | Positional traffic stem plus AI service instances with UID/performance/path data; the companion `.trf` supplies timed stop schedules. |
| `Events` | Timed, location-based, or action-based scenario events and their outcomes. |
| `ActivityObjects` | Placed loose consists with embedded vehicle definitions; restrictions and failures have separate sibling containers. |
| `ActivityFailedSignals` | Signals configured to fail during the activity. |
| `ActivityRestrictedSpeedZones` | Activity-specific restricted-speed areas or intervals. |
| `PlatformNumPassengersWaiting` | Platform passenger-loading state where present. |
| `NextServiceUID` / `NextActivityObjectUID` | UID allocation state used by editors or activity object records. |

The presence and cardinality of optional groups vary across files and implementations. Do not make an empty optional group equivalent to an absent group during a lossless rewrite.

## Player and AI services

The player and AI relationships are distinct:

```mermaid
flowchart LR
    ACT[activity.act] -->|RouteID| TRK[route.trk]
    ACT -->|PathID| PAT[path.pat]
    ACT -->|player service| SRV[service.srv]
    ACT -->|AI traffic| TRF[traffic.trf]
    SRV -->|Train_Config| CON[consist.con]
    SRV -->|PathID| PAT
    TRF -->|service definitions| SRV
```

A player activity normally selects one player service. That service connects a consist with a path and timetable. AI traffic can select a traffic definition containing multiple AI service entries, each with its own timing and path/service data. The exact filename lookup and whether a particular producer embeds or externalizes a definition must be validated against the activity itself; preserve both the serialized reference and any embedded block.

These links cross several file-local identity domains. Apply the common resolution states and filename-reference preservation rules in [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]] rather than reducing them to resolved paths alone.

Detailed `.srv` and `.trf` schemas belong on separate pages because those files can be reused by more than one activity and are not merely nested activity records. See [[service files (`.srv`)|MSTS-Service-Files]] and [[traffic files (`.trf`)|MSTS-Traffic-Files]].

The repeated `Service_Definition` token is owner-dependent: the `.srv` root defines the consist/path and nested stop template; the activity AI record begins with service stem and clock start, then UID and per-stop performance; the external `.trf` record begins with service stem and clock start, then arrival/departure stop fields. FTS pairs AI activity and external schedule records by service stem **and start time**, not UID or display name. See [[activity versus traffic records|MSTS-Traffic-Files#activity-versus-traffic-records]] for the distinct grammars.

The player wrapper instead contains `Player_Traffic_Definition ( start ... )`. TSRE5 and observed content also retain player UID/performance metadata outside that nested schedule, although the examined FTS player reader does not model it. Preserve it rather than treating reader omissions as invalid source records. Schedule start/arrival/departure values use a clock-time domain, unlike the elapsed time-event threshold below; see [[schedule fields and time domains|MSTS-Traffic-Files#schedule-fields-and-time-domains]].

## Events and objects

The examined activity implementations group events into three broad categories:

- `EventCategoryAction`: tests a condition such as wagon assembly, pickup, station stops, or reaching a speed;
- `EventCategoryLocation`: tests reaching a configured location, optionally while stopped; and
- `EventCategoryTime`: tests an elapsed-time threshold in the examined derived runtime.

An action **condition** is not the same as an outcome **effect**. Do not classify all scenario objects, restrictions, signal failures, or later runtime commands as original action-event types.

Events commonly carry an identifier, activation level, and outcome links or messages. FTS/Open Rails and TSRE5 corroborate the structural records below. Their runtime interpretations remain implementation evidence, not newly reproduced MSTS experiments.

Placed consists, failed signals, platform passenger overrides, and restricted-speed zones are separate activity record families, described below. TSRE5 may represent several of them with one editor object class; that does not make them all children of serialized `ActivityObjects`.

### Trigger records

`Events` contains repeated category blocks without a leading count in the examined readers. The following is a structural illustration, not a mandatory-field template:

```text
Events (
    EventCategoryLocation (
        EventTypeLocation ( )
        ID ( event-id )
        Activation_Level ( level )
        Name ( "event name" )
        Location ( tile-x tile-z local-x local-z radius )
        TriggerOnStop ( boolean-value )
        Outcomes ( ... )
    )
    EventCategoryTime (
        ID ( event-id )
        Activation_Level ( level )
        Time ( elapsed-time )
        Outcomes ( ... )
    )
    EventCategoryAction (
        EventTypeReachSpeed ( )
        ID ( event-id )
        Activation_Level ( level )
        Speed ( threshold )
        Outcomes ( ... )
    )
)
```

Keep category, empty type marker, event ID, activation value, and payload as separate fields. TSRE5 writes an `EventTypeTime ( )` marker; the examined FTS time reader does not explicitly consume that marker. Do not insert or remove markers merely to match one reader's normalized model.

The location tuple has no elevation: its fifth value is a radius, not Y. FTS builds a runtime location with Y set to zero and reads the radius with a distance-unit category. TSRE5 independently reads and writes five values. See [[coordinates and identity|MSTS-Coordinates-and-Identity#location-record-catalog]].

The examined FTS runtime evaluates location proximity through track-traveller distance in either direction, not simply a three-dimensional Euclidean sphere. `TriggerOnStop` additionally gates on a small speed threshold. Those details must not be promoted to original MSTS tolerances.

FTS reads `Time` through its time-unit reader, casts it to an integer, and compares it with simulation clock time minus activity start time. It therefore implements an elapsed-seconds threshold rather than a time-of-day field. Original accepted fractions, negative times, pause/save behavior, and exact firing boundaries remain unconfirmed.

### Action conditions and wagon references

Both parser lineages recognize these condition markers:

| Marker | Condition family; exact runtime behavior remains consumer-specific |
| --- | --- |
| `EventTypeAllStops` | Station-stop task completion. |
| `EventTypeAssembleTrain` | Formation matches the specified wagon list. |
| `EventTypeAssembleTrainAtLocation` | Formation and siding/location condition. |
| `EventTypeDropOffWagonsAtLocation` | Wagon drop-off at a siding/location. |
| `EventTypePickUpWagons` | Specified wagons join the player train. |
| `EventTypePickUpPassengers` | Passenger-related task marker; parser recognition alone does not establish an implemented trigger. |
| `EventTypeReachSpeed` | Speed threshold, using a speed-unit reader in FTS. |

The examined FTS runtime has no trigger implementation in its passenger-pickup switch branch. TSRE5 additionally recognizes `EventTypePickUp` and a three-value `PickupIdAndAmount` record not modeled by the examined FTS action reader. Retain those as an independent-editor-supported variant; original provenance and tuple semantics remain unresolved.

Wagon tasks can carry an event-level `SidingItem` and an ordered, count-free `Wagon_List`:

```text
Wagon_List (
    UiD ( wagon-reference )
    SidingItem ( siding-reference )
    Description ( "task description" )
    ...
)
```

The repetitions are flat record groups, not nested `Wagon` objects. TSRE5 begins a group on `UiD`; FTS remembers that UID and creates the modeled entry on `SidingItem`, then applies a following description. Preserve grouping and source order. A missing description is not a missing wagon; reordered or incomplete groups can behave differently across readers.

`SidingItem` is a TDB item reference, not a world UID or event ID. FTS's event-level lookup expects a `SidingItem` and follows its paired endpoint. Do not silently substitute a per-wagon siding when the event-level field is absent: a parser comment suggests that variant, but the examined runtime does not establish a general fallback.

The FTS runtime splits a work-order wagon UID into high/low 16-bit components to construct its runtime car identifier. This is not a direct reference to an `.eng`/`.wag` filename, nor permission to replace it with consist position. The full packed identity's original allocation semantics remain open.

The historical empty marker `Reversable_Event ( )` is recognized by both implementations. FTS also accepts `Reversible_Event ( )`. Preserve the original spelling and presence; do not equate an absent marker with an explicit Boolean record.

### Outcomes and activation

Both implementations support these core outcome records:

| Record | Serialized payload | FTS runtime interpretation |
| --- | --- | --- |
| `DisplayMessage` | String | Message associated with the triggered event. |
| `ActivitySuccess` | Empty block | Completes the activity successfully. |
| `ActivityFail` | String | Completes the activity unsuccessfully, with explanatory text. |
| `ActivateEvent` | Event ID | Sets matching target activation level to 1. |
| `RestoreActLevel` | Event ID | Restores the target's original activation level. |
| `IncActLevel` / `DecActLevel` | Event ID | Adds/subtracts one from matching target activation levels. |

Outcome IDs resolve within the activity's event domain, not by ordinal position or service UID. Duplicate event IDs are ambiguous; the examined FTS outcome loops can affect every matching ID.

FTS monitors events with positive activation levels and ordinarily only before their first trigger, with separate reversible-event handling. Non-reversible completion disables monitoring by setting the event level to zero. It processes activation, restoration, decrement, and increment lists in that fixed order, rather than preserving interleaved source order across outcome kinds. These are derived runtime rules, not proof of MSTS evaluation order.

TSRE5 retains an ordered outcome vector, whereas FTS normalizes activation changes into per-kind lists and messages/completion into scalar properties. Repeated messages or conflicting completion outcomes can therefore lose information or gain consumer-specific precedence. Preserve the syntax-level list and report conflicts rather than flattening it to one successful outcome.

TSRE5 also names `StartIgnoringSpeedLimits` and `StopIgnoringSpeedLimits`, which the examined FTS outcome reader does not model. Their presence is editor evidence only. Similarly, a derived source comment about an original editor limit of four outcomes is not sufficient here to impose a universal file cardinality limit.

### Event extension boundaries

The Open Rails manual's **Activity location events for other trains** section documents:

```text
ORTSTriggeringTrain ( "service-name" starting-time-of-day )
```

This extends location triggers to an AI service. The optional second value is its start time of day in seconds, used to distinguish instances sharing a service name; the manual allows omission when the service name is unique. This time domain differs from the elapsed `Time` trigger. Resolve the service/instance through [[service|MSTS-Service-Files]] and [[traffic|MSTS-Traffic-Files]] context, not through the event-ID table.

The manual also documents `ORTSContinue` for message-window behavior and activity extension files that modify base events by ID. In an extension event, `ID` must be first and must match a base event; the examined FTS modifier also checks category compatibility. That ordering constraint is extension-specific, not a demonstrated requirement for every base event.

`ORTSActSoundFile`, `ORTSActivitySound`, `ORTSWeatherChange`, and `ORTSRestartWaitingTrain` have implementation-specific owners and payloads. Do not move them freely between event and `Outcomes` blocks: TSRE5's writer translates some sound/weather forms, and different generations of the derived reader recognize different forms.

For validation, check event-ID uniqueness and links, category/type agreement, wagon-group ordering, siding item types, coordinate arity, numeric domains, and service-instance resolution independently. Preserve unknown conditions, outcomes, raw values, spelling variants, and repeated records. No original MSTS execution or Activity Editor round-trip result is claimed for this increment.

## Activity objects and loose consists

`ActivityObjects` contains repeated `ActivityObject` blocks without a leading count in FTS and TSRE5. The examined object kind is `ObjectType ( WagonsList )`; the FTS reader explicitly expects that spelling. Other object kinds are not established by these readers.

```text
ActivityObjects (
    ActivityObject (
        ObjectType ( WagonsList )
        Train_Config (
            TrainCfg ( ""
                Name ( "Example loose consist" )
                Serial ( serial-value )
                MaxVelocity ( value-a value-b )
                NextWagonUID ( next-local-uid )
                Durability ( value )
                Wagon (
                    WagonData ( vehicle-basename trainset-folder )
                    UiD ( local-vehicle-uid )
                    Flip ( )
                )
                ... further Wagon or Engine entries ...
            )
        )
        Direction ( raw-direction )
        ID ( activity-object-id )
        Tile ( tile-x tile-z local-x local-z )
    )
)
```

This is an illustrative grammar, not a required-field template. The empty positional string in `TrainCfg` is observed in the SCE sample; preserve it independently of the nested display `Name`. `Flip ( )` is an optional presence marker: omit it for the unflipped source state rather than writing a Boolean payload.

The activity's `Train_Config` contains an **embedded formation**, unlike `.srv` `Train_Config ( consist-stem )`, which references an external `.con`. The shared `TrainCfg` and vehicle grammar is described in [[consist files|MSTS-Consist-Files]]. `WagonData` / `EngineData` carry **vehicle basename first, trainset folder second**; vehicles still resolve under the shared `TRAINS/TRAINSET` tree.

| Record/domain | Preservation and interpretation |
| --- | --- |
| `ID` | Activity object identity, separate from event `ID`, world `UiD`, or track-item ID. The sample includes `32769`; that is not evidence that all legal IDs start there. |
| Vehicle `UiD` | Local to the embedded formation; not its ordinal or the parent object's ID. |
| `NextActivityObjectUID` / `NextWagonUID` | Editor allocation metadata at different ownership levels; do not renumber existing identities from these values. FTS discards `NextWagonUID` after reading it. |
| `Tile` | Four values: two integer tile coordinates followed by horizontal local X/Z. No elevation or heading is serialized in this tuple. FTS constructs a location with Y=0 before track placement. |
| `Direction` | Separate numeric placement/orientation selector. Preserve the whole value, not merely a Boolean projection. |

**Direction disagreement:** the FTS model comment says zero means forward and nonzero reverse, but its actual static-consist runtime chooses reverse track travel for zero and ahead for other values, explicitly mentioning `18` and `131`. TSRE5 normalizes positive values to `1` for placement and edits direction with `abs(direction - 1)`. The SCE sample contains `131`. These are implementation/observed behaviors, not a resolved original enumeration or proof of a bit mask; do not rewrite `131` to `1` during a lossless save.

FTS `InitializeStaticConsists` builds runtime static trains from these records, traverses vehicles in reverse source order, and inverts source `Flip` for its runtime car model. It then adjusts the placement traveller by half a car length; its comment interprets the source point as a car centre rather than a coupler. TSRE5 independently snaps the horizontal point to track. Preserve source vehicle order and source `Flip` separately from runtime normalization; original anchoring tolerances, direction mapping, and car-centre convention remain untested.

The derived runtime forms car identity from parent object ID plus local vehicle UID. Event wagon references use a packed high/low 16-bit identity in the examined event runtime, linking the two domains. This does not justify truncating arbitrary IDs or assuming every producer allocates them identically. See [action conditions and wagon references](#action-conditions-and-wagon-references).

## Restricted-speed zones

Speed zones are siblings of `ActivityObjects` within `Tr_Activity_File`, not a loose-consist object type:

```text
ActivityRestrictedSpeedZones (
    ActivityRestrictedSpeedZone (
        StartPosition ( tile-x tile-z local-x local-z )
        EndPosition ( tile-x tile-z local-x local-z )
    )
    ... further zones ...
)
```

FTS and TSRE5 corroborate the repeated count-free grammar and four-value endpoints. FTS reads two integers followed by two floats, supplies Y=0, and resolves endpoints onto track. The older grammar comment in FTS `ActivityFile.cs` says four integers; it is less precise than the actual reader and independent writer. Preserve fractional local coordinates rather than applying that comment as a numeric restriction. The SCE sample contains two zones with this structure.

There is **no per-zone speed, direction, radius, or ID field in the examined grammar**. Do not invent one or confuse these endpoints with the five-value event `Location`. In FTS, route import maps `.trk` `TempRestrictedSpeed` into the route model's temporary restriction, and `Activity.AddRestrictZones` uses it to create runtime start/end/warning speedposts. These generated posts and their placement are derived state, not serialized TDB speedpost records to append to the route.

The Open Rails manual's **Restricted speed zones defined in activities** section describes compatibility behavior and Track Monitor start/end presentation. It does not specify the endpoint serialization or prove original geometric matching tolerances. Keep endpoint order, route context, and absent/empty container state; do not sort endpoints by tile or assume the zone is an axis-aligned rectangle. Path resolution across junctions, reversed endpoints, malformed zones, and missing/invalid route restriction values remain open.

## Failed signals

```text
ActivityFailedSignals (
    ActivityFailedSignal ( signal-track-item-id )
    ... further references ...
)
```

FTS stores repeated integer references; TSRE5 independently reads/writes the same blocks and uses the referenced rail TDB track item to find a node and drawing position. This supports a **TDB track-item reference**, not a signal-type number, shape subobject index, world signal UID, script name, or runtime signal-array index. Validate that the target is a signal item in the owning route, preserving unresolved references and duplicates.

TSRE5 gives its editor wrapper a separate list-index ID; that editor ID is not an additional serialized field. Although FTS parses `FailedSignals`, no consumer applying these failures was located in the examined FTS source search. Parsing is therefore **not** evidence of implemented failure effects, original MSTS support details, forced aspect, failure duration, or script interaction. No failed-signal record was found in the inspected local activity corpus; the grammar/reference interpretation here rests on implementation evidence, not an observed sample or original-runtime experiment.

## Platform passenger overrides

```text
PlatformNumPassengersWaiting (
    PlatformData ( platform-track-item-id passenger-count )
    ... further overrides ...
)
```

FTS and TSRE5 corroborate a count-free list of two-value records; FTS reads both as integers. The first value is the **platform TDB track-item reference**, not a station-name index; the second is a passenger count, not dwell time or percentage. The SCE sample includes counts `54`, `100`, and `200`.

In FTS `SignalEnvironment.ProcessPlatforms`, an activity record overrides the platform's TDB-derived passenger count by matching **either endpoint** of the paired platform. Unresolved references generate a warning. Repeated overrides are processed in order, so later entries matching the same platform overwrite earlier ones in that runtime; this is not an original MSTS duplicate policy.

The Open Rails manual's **Stop Time at Stations** explicitly says it reads passenger numbers defined by the MSTS Activity Editor and describes boarding-time calculations. Those calculations depend on vehicle/passenger/platform state; the serialized count is not a guaranteed fixed stop duration. Do not copy derived dwell calculations back into `PlatformData`. Original accepted ranges, negative/sentinel handling, duplicate policy, and either-endpoint acceptance still need independent original evidence.

All four families must retain their owning container, serialized order, unknown records, identity domain, and unresolved state. The read-only SCE observations are community content with unverified producer/modification history, not authenticated original MSTS distribution files; their byte identity is recorded in the [[source register|MSTS-Research-Sources#activity-placement-and-override-evidence]].

## Implementation differences

Open Rails and FTS share the MSTS parser lineage and should be treated as one derived implementation source. TSRE5 independently parses and edits activity headers, services, traffic, events, objects, and timetables, corroborating the broad file organization. Agreement does not prove that every event or field was supported by original MSTS.

Notable boundaries include:

- Open Rails-specific `ORTS` records and AI behavior options are extensions.
- Parser defaults can differ for activity mode, fuel, voltage, duration, and optional groups.
- Later tools differ in activation behavior, static-consist orientation, placement normalization, and consumption of parsed override records.
- Filename references must be resolved relative to the route and shared `TRAINS` trees without replacing the raw serialized names.

## Validation checklist

- Confirm the SIMISA envelope, encoding, and `Tr_Activity` root before parsing.
- Validate `RouteID` against the selected route definition without rewriting its original spelling.
- Resolve `PathID`, player service, traffic, and consist references using producer-specific lookup rules.
- Validate counted groups and preserve their original counts, order, and empty-versus-absent state.
- Check activity event links, object UIDs, and path/track references without deleting unresolved records.
- Keep player service data distinct from AI traffic service data.
- Preserve unknown records and Open Rails extension blocks separately from the original field model.
- Retain raw time, speed, fuel, voltage, and difficulty values until units and defaults are confirmed.
- Validate embedded formation vehicle UIDs separately from parent object/event IDs; retain source order, `Flip` markers, and non-Boolean `Direction` values.
- Check horizontal endpoint arity and track resolution; keep runtime-generated temporary speedposts out of serialized route data.
- Resolve failed-signal and platform passenger references by track-item type; report duplicates, unknown ranges, and unsupported runtime effects rather than deleting them.

## Open questions

- Confirm the complete original MSTS `Tr_Activity_Header` and `Tr_Activity_File` grammar from original content or primary documentation.
- Establish the exact activity signature, encoding variants, required records, and ordering rules.
- Determine `CompleteActivity`, `Type`, `Mode`, `Duration`, `Difficulty`, and the two `Voltage` values.
- Confirm the units and defaults for starting speed and fuel/resource fields.
- Separate original MSTS events and outcome behavior from Open Rails extensions.
- Confirm original editor schedule regeneration and conflict handling between the documented embedded player schedules and `.srv` stop templates.
- Measure how missing paths, services, traffic, consists, signals, and activity objects are handled by MSTS and the Route Editor.
- Confirm original MSTS activation-level evaluation order, location tolerances, packed wagon identity allocation, duplicate-ID behavior, and repeated/conflicting outcome handling; derived behavior is documented above.
- Resolve loose-consist direction values/anchor conventions, failed-signal effects, speed-zone path matching, and passenger override ranges/duplicates against original documentation or controlled experiments.

## Sources

- Open Rails [`ActivityFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/ActivityFile.cs): derived parser and documented activity grammar.
- Open Rails [`AIPath.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Simulation/Simulation/AIs/AIPath.cs) and [`ActivityLoader.cs`](https://github.com/openrails/openrails/blob/master/Source/ContentChecker/ActivityLoader.cs): runtime path integration and content loading.
- TSRE5 [`Activity.h`](https://github.com/GokuMK/TSRE5/blob/master/Activity.h), [`Activity.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Activity.cpp), [`ActivityEvent.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityEvent.h), and [`ActivityTimetable.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityTimetable.h): independent activity-editor structure and event evidence.
- *Activity Editor by Dirk Roscher*, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: community/tool-design evidence, not a complete file specification.
- FTS [`ActivityEvent.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/ActivityEvent.cs), [`TrainCar.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrainCar.cs), [event runtime](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/Activities/EventWrapper.cs), and [activity scheduling](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/Activities/Activity.cs): derived implementation contracts, not original-runtime confirmation.
- TSRE5 [`ActivityEvent.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ActivityEvent.cpp): independent parser/writer evidence for conditions, outcomes, flat wagon groups, spelling variants, and implementation-only differences.
- Open Rails [Train Operation manual](https://open-rails.readthedocs.io/en/latest/operation.html), sections **Activity location events for other trains**, **No Halt by Activity Message Box**, and the activity-extension-file discussion, accessed 25 October 2026. These describe Open Rails features, not original MSTS extensions.
- FTS [`Activity.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Activity.cs), object/zone/failure/passenger models; [`TrainCar.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrainCar.cs), `TrainSet` / `Wagon`; runtime [`Simulator.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/Simulator.cs), `InitializeStaticConsists`; [`Activity.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/Activities/Activity.cs), `AddRestrictZones`; [`SignalEnvironment.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/Signalling/SignalEnvironment.cs), `ProcessPlatforms`; and [`RouteModelImportHandler.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Models.Imported/ImportHandler/TrainSimulator/RouteModelImportHandler.cs), temporary-speed import: derived grammar and consumption boundaries.
- TSRE5 [`ActivityObject.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ActivityObject.cpp), `load`, `save`, and `FailedSignalData::render`; [`Activity.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Activity.cpp), family dispatch and passenger pairs; [`Consist.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Consist.cpp), `save` and `initOnTrack`: independent grammar, reference, orientation, and placement evidence, inspected 25 October 2026.
- Open Rails [Train Operation manual](https://open-rails.readthedocs.io/en/latest/operation.html), **Restricted speed zones defined in activities** and **Stop Time at Stations**, accessed 25 October 2026: published compatibility/boarding behavior, not a complete serialization specification.
- Read-only SCE activity sample: provenance and byte identity under [[Activity placement and override evidence|MSTS-Research-Sources#activity-placement-and-override-evidence]].
- [[Path files (`.pat`)|MSTS-Path-Files]], [[route definition (`.trk`)|MSTS-Route-Definition]], and [[MSTS content|MSTS-Content]]: related path, route, and content-tree contracts.

See [[MSTS research source register|MSTS-Research-Sources]] for provenance and evidence classification.
