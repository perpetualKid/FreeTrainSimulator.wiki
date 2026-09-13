# Service files (`.srv`)

An MSTS service file defines a train service: the consist to run, the path it follows, its start time, and timetable data. Service files normally reside in `ROUTES/<route>/SERVICES/` and are referenced by activities or traffic definitions. A service is reusable content; it is not the same thing as an activity and does not contain the complete scenario event set.

This page describes the common structure exposed by Open Rails and FTS. Those parsers share ancestry; TSRE5 activity and service tooling provides independent editor evidence. Original MSTS documentation has not yet established a complete `.srv` grammar or all units. Unresolved time, acceleration, efficiency, and default semantics follow [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].

**On this page**

- **Structure:** [Serialization and outline](#serialization-and-outline) · [Core records](#core-records)
- **Integration:** [Cross-file relationships](#cross-file-relationships) · [Implementation differences and open questions](#implementation-differences-and-open-questions)
- **Preservation:** [Validation](#validation-checklist) · [Sources](#sources)

## Serialization and outline

A service uses Kuju/SIMISA structured serialization. A simplified outline is:

```text
SIMISA...service-signature...

Service_Definition (
    Serial ( version )
    Name ( service-name )
    Train_Config ( consist-name )
    PathID ( path-name )
    MaxWheelAcceleration ( value )
    Efficiency ( value )
    TimeTable ( ... )
)
```

The exact signature and encoding must be detected from the file. Preserve unknown records, raw values, count fields, record order, and absent-versus-explicit values.

## Core records

| Record | Working interpretation | Evidence status |
| --- | --- | --- |
| `Serial` | Service format/version value | Common implementation field; accepted versions need corpus testing. |
| `Name` | Service display or reference name | FTS/Open Rails and TSRE5 evidence. |
| `Train_Config` | Consist name, normally resolved under `TRAINS/CONSISTS/` | Cross-file implementation evidence; exact lookup rules remain open. |
| `PathID` | Path name, normally resolved under the route's `PATHS/` directory | Cross-file implementation evidence. |
| `MaxWheelAcceleration` | Maximum wheel acceleration value | Parser field; units and defaults require original-content confirmation. |
| `Efficiency` | Service efficiency value | Parser field; runtime scale and default require testing. |
| `TimeTable` | Ordered timetable data for path stations/points | Implementations expose arrival/departure, distance, skip, and platform data. |

A timetable commonly carries station arrival and departure times, distance along the path, platform identifiers, and skip or efficiency values. Preserve the ordering because it represents the service's progression along the selected path.

## Cross-file relationships

Service, path, and consist logical names and filename candidates follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

```mermaid
flowchart LR
    ACT[activity.act] -->|player or AI service reference| SRV[service.srv]
    SRV -->|Train_Config| CON[consist.con]
    SRV -->|PathID| PAT[path.pat]
    PAT -->|spatial anchors| TDB[route.tdb]
    SRV -->|route context| TRK[route.trk]
```

A service's consist selects rolling-stock vehicles through the consist file, while `PathID` selects a `.pat` path whose points must resolve onto the route's TDB. The same service can participate in more than one activity, so a service parser must not attach activity-only events or objects to the `.srv` model.

## Implementation differences and open questions

FTS/Open Rails parse services as part of the derived MSTS format lineage. TSRE5 independently edits service and timetable data, supporting the broad consist/path/timetable relationship. Numeric types, defaults, timetable storage, and error handling can differ.

The exact service signature, required timetable records, time units, distance units, station/platform ID bases, efficiency scale, and behavior for missing consist or path files remain to be confirmed. Preserve unresolved timetable fields rather than calculating replacements from path geometry.

## Validation checklist

- Detect the actual SIMISA envelope and encoding.
- Validate the root and preserve the declared serial value.
- Resolve `Train_Config` and `PathID` without replacing the raw names.
- Validate timetable order, counts, station/platform references, and path distances.
- Preserve unknown timetable records, duplicate entries, skipped stops, and raw time values.
- Keep service data separate from activity events and traffic-list metadata.

## Sources

- Open Rails [`ServiceFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/ServiceFile.cs): derived service parser and timetable records.
- FTS service format code in the [`Orts.Formats.Msts`](https://github.com/perpetualKid/FreeTrainSimulator/tree/development/Source/Orts.Formats/Msts) source tree: derived format implementation.
- TSRE5 activity/service structures in [`Activity.h`](https://github.com/GokuMK/TSRE5/blob/master/Activity.h) and [`ActivityTimetable.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityTimetable.h): independent editor evidence.
- [[Activity files (`.act`)|MSTS-Activity-Files]] and [[Path files (`.pat`)|MSTS-Path-Files]]: consuming activity and path contracts.
