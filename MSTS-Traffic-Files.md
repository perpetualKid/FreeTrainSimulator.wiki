# Traffic files (`.trf`)

An MSTS traffic file defines a collection of AI service entries that can be scheduled as traffic in an activity. Traffic files normally reside in `ROUTES/<route>/TRAFFIC/` and are selected from an activity's traffic definition. They reference path and service-related data but do not replace the player service or the activity event model.

This page describes the structure exposed by Open Rails and FTS. Those parsers share ancestry; TSRE5 provides independent activity-editor evidence for traffic and service structures. Original MSTS documentation has not yet established a complete `.trf` grammar or every traffic scheduling rule.

**On this page**

- **Structure:** [Serialization and outline](#serialization-and-outline) · [Traffic and service records](#traffic-and-service-records)
- **Integration:** [Cross-file relationships](#cross-file-relationships) · [Implementation differences and open questions](#implementation-differences-and-open-questions)
- **Preservation:** [Validation](#validation-checklist) · [Sources](#sources)

## Serialization and outline

A traffic file uses Kuju/SIMISA structured serialization. A simplified outline is:

```text
SIMISA...traffic-signature...

Traffic_Definition (
    Serial ( version )
    Name ( traffic-name )
    Service_Definition (
        Serial ( version )
        Name ( service-name )
        UiD ( identifier )
        Time ( seconds-or-time-value )
        Efficiency ( ... )
        SkipCount ( ... )
        DistanceDownPath ( ... )
        PlatformStartID ( ... )
    )
    ...
)
```

The actual signature, encoding, counts, and optional records must be read from bytes and preserved as serialized. The outline is not a complete valid file.

## Traffic and service records

| Record | Working interpretation | Evidence status |
| --- | --- | --- |
| `Serial` | Traffic or service format/version value | Implementation field; version rules need corpus testing. |
| `Name` | Traffic-list or AI-service name | FTS/Open Rails and TSRE5 evidence. |
| `UiD` | AI-service identifier within the traffic definition | Implementation evidence; uniqueness scope and index base require confirmation. |
| `Time` | AI-service start or spawn time | Implementations use a time value, commonly seconds from midnight; original units remain unverified. |
| `Efficiency` | Per-stop or service efficiency values | Implementation field; scale and count rules need testing. |
| `SkipCount` | Stop-skipping values associated with timetable points | Implementation field; preserve raw list and order. |
| `DistanceDownPath` | Positions along the selected path | Implementations interpret these as distances; units and indexing require original-content confirmation. |
| `PlatformStartID` | Platform identifiers for service stops | Cross-file implementation evidence; ID ownership and base require testing. |

A traffic definition commonly contains multiple `Service_Definition` records. It should be represented as an ordered collection rather than a map because order, duplicate names, and duplicate IDs may be meaningful to a producer or editor.

## Cross-file relationships

```mermaid
flowchart LR
    ACT[activity.act] -->|traffic definition| TRF[traffic.trf]
    TRF -->|AI service entries| AI[AI services]
    AI -->|path/service data| SRV[service.srv]
    SRV -->|PathID| PAT[path.pat]
    PAT -->|network resolution| TDB[route.tdb]
    AI -->|vehicle selection through service/consist data| CON[consist.con]
```

An activity can select traffic separately from its player service. Do not merge AI entries into the player service model: their timing, UID, path, and timetable data can use different structures and defaults. Detailed service and consist relationships are documented in [[service files (`.srv`)|MSTS-Service-Files]]. Preserve unresolved timing, distance, scale, and default states according to [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].
.
## Implementation differences and open questions

FTS/Open Rails provide the derived parser lineage and can convert some player-timetable data into AI traffic service definitions. TSRE5 independently edits traffic and activity data. Agreement supports the collection structure, but not original MSTS runtime behavior.

The exact traffic signature, service-reference resolution, time units, UID scope, platform-ID base, list ordering, duplicate handling, and behavior for missing paths or consists remain unresolved. Open Rails conversion behavior must not be treated as proof of an original MSTS export operation.

## Validation checklist

- Detect and retain the actual SIMISA envelope and encoding.
- Validate the traffic root, serial value, and all declared counts.
- Preserve the ordered service list, duplicate names/IDs, and unknown records.
- Check service times, path distances, platform IDs, and skip lists without normalizing uncertain units.
- Resolve referenced paths and consists in the selected route context.
- Keep traffic-list data separate from activity events, player service data, and Open Rails extensions.

## Sources

- Open Rails [`TrafficFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/TrafficFile.cs): derived traffic parser and service definitions.
- FTS traffic format code in the [`Orts.Formats.Msts`](https://github.com/perpetualKid/FreeTrainSimulator/tree/development/Source/Orts.Formats/Msts) source tree: derived format implementation.
- TSRE5 [`Activity.h`](https://github.com/GokuMK/TSRE5/blob/master/Activity.h) and [`Activity.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Activity.cpp): independent traffic/activity structure evidence.
- [[Activity files (`.act`)|MSTS-Activity-Files]] and [[service files (`.srv`)|MSTS-Service-Files]]: consuming activity and service contracts.
