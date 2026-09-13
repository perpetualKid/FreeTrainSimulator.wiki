# Activity files (`.act`)

An MSTS activity defines a runnable scenario on one route. It combines route and timing metadata, the player service, optional AI traffic, activity events, and activity-specific objects or restrictions. Activity files normally reside in `ROUTES/<route>/ACTIVITIES/` and are loaded together with the route's `.trk`, track database, paths, services, traffic definitions, consists, and rolling stock.

The schema below is reconstructed from Open Rails and FTS format code, with TSRE5 providing an independent activity-editor implementation. These implementations establish a broad common structure, not a complete original MSTS specification. Open Rails extensions must remain separate from the original field set.

**On this page**

- **Structure:** [Serialization](#serialization) · [Header](#activity-header) · [Activity file block](#activity-file-block)
- **Integration:** [Player and AI services](#player-and-ai-services) · [Events and objects](#events-and-objects)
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

Activity logical IDs, operation filenames, implied extensions, and resolution states follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].
| `Voltage` | Two-value electrical state/reference | The second value remains unresolved. |

Open Rails adds header and activity options that are not evidence of original MSTS, including population-file references and AI level-crossing horn settings. Preserve such records under an explicit extension layer.

## Activity file block

`Tr_Activity_File` contains the executable scenario content:

| Record or group | Role |
| --- | --- |
| `Player_Service_Definition` | Identifies the player service and its embedded player timetable/path information. |
| `Traffic_Definition` | Selects or contains AI traffic definitions; detailed traffic is normally supplied by a `.trf` file. |
| `Events` | Timed, location-based, or action-based scenario events and their outcomes. |
| `ActivityObjects` | Activity-specific placed consists, loose wagons, speed restrictions, and related objects. |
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

Detailed `.srv` and `.trf` schemas belong on separate pages because those files can be reused by more than one activity and are not merely nested activity records. See [[service files (`.srv`)|MSTS-Service-Files]] and [[traffic files (`.trf`)|MSTS-Traffic-Files]] when those pages are available.

## Events and objects

The examined activity implementations group events into three broad categories:

- `EventCategoryAction`: an action such as a stop, speed restriction change, consist spawn, signal failure, pickup, load/unload operation, or outcome trigger;
- `EventCategoryLocation`: activation after the player or another train reaches a location or radius; and
- `EventCategoryTime`: activation at an absolute or activity-relative time.

Events commonly carry an identifier, activation level, and outcome links or messages. Open Rails supports additional event actions, sound references, weather changes, and outcome behavior. Those capabilities should be documented as implementation extensions until original MSTS activity files or controlled experiments establish otherwise.

Activity objects can refer to consists, signals, platforms, hazards, speed zones, and world coordinates. Their IDs and coordinates should be retained even if the referenced route item or world object cannot currently be resolved.

## Implementation differences

Open Rails and FTS share the MSTS parser lineage and should be treated as one derived implementation source. TSRE5 independently parses and edits activity headers, services, traffic, events, objects, and timetables, corroborating the broad file organization. Agreement does not prove that every event or field was supported by original MSTS.

Notable boundaries include:

- Open Rails-specific `ORTS` records and AI behavior options are extensions.
- Parser defaults can differ for activity mode, fuel, voltage, duration, and optional groups.
- Event outcomes and activity restricted-speed structures have richer support in later tools than the original MSTS behavior currently documented here.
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

## Open questions

- Confirm the complete original MSTS `Tr_Activity_Header` and `Tr_Activity_File` grammar from original content or primary documentation.
- Establish the exact activity signature, encoding variants, required records, and ordering rules.
- Determine `CompleteActivity`, `Type`, `Mode`, `Duration`, `Difficulty`, and the two `Voltage` values.
- Confirm the units and defaults for starting speed and fuel/resource fields.
- Separate original MSTS events and outcome behavior from Open Rails extensions.
- Document the exact relationship between embedded player timetable data and external `.srv` files.
- Measure how missing paths, services, traffic, consists, signals, and activity objects are handled by MSTS and the Route Editor.
- Confirm event activation-level semantics, location tolerances, UID allocation, and duplicate-ID behavior.

## Sources

- Open Rails [`ActivityFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/ActivityFile.cs): derived parser and documented activity grammar.
- Open Rails [`AIPath.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Simulation/Simulation/AIs/AIPath.cs) and [`ActivityLoader.cs`](https://github.com/openrails/openrails/blob/master/Source/ContentChecker/ActivityLoader.cs): runtime path integration and content loading.
- TSRE5 [`Activity.h`](https://github.com/GokuMK/TSRE5/blob/master/Activity.h), [`Activity.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Activity.cpp), [`ActivityEvent.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityEvent.h), and [`ActivityTimetable.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityTimetable.h): independent activity-editor structure and event evidence.
- *Activity Editor by Dirk Roscher*, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: community/tool-design evidence, not a complete file specification.
- [[Path files (`.pat`)|MSTS-Path-Files]], [[route definition (`.trk`)|MSTS-Route-Definition]], and [[MSTS content|MSTS-Content]]: related path, route, and content-tree contracts.

See [[MSTS research source register|MSTS-Research-Sources]] for provenance and evidence classification.
