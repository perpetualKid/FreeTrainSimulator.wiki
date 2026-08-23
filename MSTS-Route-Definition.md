# Route definition (`.trk`)

An MSTS route definition file describes a route's identity, display metadata, starting position, environment choices, and selected track/electrification defaults. It normally resides in the route root as `<route>.trk`. The file is not the track database: its `FileName` value supplies the base name used to locate related route files such as the `.tdb` and `.rdb`.

The `.trk` schema is reconstructed from observed content and implementations. FTS and Open Rails share parser ancestry, while TSRE5 provides an independent route-editor implementation. The original MSTS/Kuju documentation and the private primary-document archive have not yet supplied a complete `.trk` grammar.

**On this page**

- **Structure:** [Serialization](#serialization) · [Root fields](#root-fields)
- **Relationships:** [Cross-file references](#cross-file-references) · [Implementation differences](#implementation-differences)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization

A route definition is a Kuju/SIMISA structured file. A simplified text outline is:

```text
SIMISA...signature...

Tr_RouteFile (
    RouteID ( route-id )
    Name ( "display name" )
    FileName ( route-base-name )
    Description ( "route description" )
    RouteStart ( tile-x tile-z local-x local-z )
    Environment ( ... )
    TrackGauge ( gauge-metres )
    SpeedLimit ( speed-value )
    ...
)
```

The outline is illustrative, not a complete valid file. Text and structured-binary representations can use the same schema, and readers must detect the actual SIMISA envelope and encoding rather than infer them from `.trk` alone. Preserve unknown, repeated, and out-of-order records when round-tripping.

## Root fields

The following records occur in the `Tr_RouteFile` root. Field names and defaults below describe implementation evidence; they do not establish that every field is required by original MSTS.

| Record | Serialized value or child structure | Working interpretation and evidence status |
| --- | --- | --- |
| `RouteID` | string | Route identifier or folder key. Supported by FTS/Open Rails and TSRE5. |
| `Name` | string | Display name. Supported by both implementation lineages. |
| `FileName` | string | Base name for related route databases. It conventionally agrees with the route key, but the exact MSTS resolution rules need experiments. |
| `Description` | string | Route description. Preserve line breaks and the original string representation. |
| `RouteStart` | four numeric values | Starting tile and local horizontal coordinates in the route coordinate system. The exact ordering and treatment of vertical or orientation data require original-content confirmation. |
| `Environment` | named environment entries | Seasonal/weather environment file selections. Implementations read a fixed set of environment names and values; preserve unknown names and entries. |
| `MaxLineVoltage` | numeric value | Electrical line voltage. FTS/Open Rails and TSRE5 read it with different numeric types; unit and zero/default behavior remain implementation-derived. |
| `TrackGauge` | numeric value | Track gauge, normally interpreted as metres by implementations. Preserve the raw value and precision. |
| `MilepostUnitsMiles` / `MilepostUnitsKilometers` | selector token | Selects the displayed milepost unit in observed implementations. Absence and conflicting selectors need producer-specific testing. |
| `Electrified` | numeric or flag value | Indicates electrification in route editors/runtimes. TSRE5 accepts hexadecimal flags while FTS/Open Rails expose boolean-like behavior; bit meanings are unresolved. |
| `OverheadWireHeight` | numeric value | Overhead-wire height, interpreted as a distance by implementations. Defaults differ and should not be normalized without producer context. |
| `SpeedLimit` | numeric value | Route default speed value. Implementations interpret it as a speed, but accepted units, scale, and default vary. |
| `DefaultSignalSMS` | string | Default signal sound-management file reference. |
| `DefaultCrossingSMS` | string | Default level-crossing sound-management file reference. |
| `DefaultWaterTowerSMS` | string | Default water-tower sound-management file reference. |
| `DefaultCoalTowerSMS` | string | Default coal-tower sound-management file reference. |
| `DefaultDieselTowerSMS` | string | Default diesel-tower sound-management file reference. |
| `Graphic` | string | Route-selection graphic reference, normally an ACE texture path. |
| `LoadingScreen` | string | Loading-screen graphic reference, normally an ACE texture path. |

Additional records occur in route files and implementation extensions. Examples include `Mountains`, `PassengerRuleSet`, `FreightRuleSet`, `SignalSet`, `GantrySet`, `TerrainErrorScale`, `TimetableTolerance`, and `ForestClearDistance`. Their presence in a parser or route corpus is not enough to establish original MSTS semantics; retain them as typed or raw extension records until their producers and units are identified.

## Cross-file references

`FileName` is the bridge from route configuration to the route's databases. A typical route relationship is:

```mermaid
flowchart LR
    TRK[route.trk] -->|FileName base| TDB[route.tdb]
    TRK -->|FileName base| RDB[route.rdb]
    TDB -->|section and shape IDs| GLOBAL[GLOBAL/tsection.dat]
    TDB -->|route dynamic IDs| ROUTE_TSECTION[route/tsection.dat]
    TRK -->|route metadata| WORLD[route WORLD and TILES]
```

The exact filename lookup rules, including case handling, alternate base names, and missing-file behavior, remain to be tested against MSTS and Route Editor. A preservation tool should retain the serialized `FileName` independently from any derived path it resolves to.

`RouteStart` uses the same tile-oriented coordinate model documented for world objects, but its four-value ordering and start-placement behavior should not be inferred solely from a runtime coordinate transform. Keep raw values and any converted editor coordinates separately.

## Implementation differences

FTS and Open Rails parse the same `Tr_RouteFile` family and therefore represent one derived implementation lineage. TSRE5 independently parses and writes the route definition, corroborating the broad root structure and many field names. Important differences include:

- TSRE5 reads `Electrified` as hexadecimal flags, while FTS/Open Rails expose a boolean-like value. No consulted source establishes the original bit assignments.
- Numeric fields use different storage types and unit wrappers. A parser's conversion to metres, metres per second, volts, or an editor default describes that implementation, not necessarily MSTS serialization.
- Environment entries are handled as a fixed set in TSRE5 and as token-processed values in FTS/Open Rails. Unknown or additional entries should not be discarded.
- `_OpenRails` blocks and route-specific extensions are Open Rails behavior. They must be preserved as extensions and must not be presented as original MSTS route-definition records.

## Validation checklist

- Confirm the SIMISA envelope and text/binary encoding before parsing.
- Require or diagnose the root `Tr_RouteFile` block according to the selected producer profile.
- Preserve `RouteID`, `Name`, `FileName`, and `Description` exactly, including absent versus explicit empty values.
- Validate that resolved `.tdb` and `.rdb` files use the intended `FileName` base without rewriting the serialized value.
- Validate `RouteStart` against the route's tile coordinate convention while retaining all raw values.
- Diagnose conflicting milepost selectors, duplicate fields, unknown fields, and implementation extensions.
- Resolve all section and shape IDs through the compatible global and route `tsection.dat` files before validating TDB/world relationships.
- Keep raw numeric tokens when unit scale, defaults, or field type is uncertain.

## Open questions

- Identify an original MSTS `.trk` corpus and confirm required, optional, repeated, and ordering-sensitive records.
- Establish the exact four-value `RouteStart` grammar and its relationship to world tile coordinates and player placement.
- Determine whether `Electrified` is a Boolean or a bit field in original MSTS and document each supported bit.
- Confirm units, defaults, and accepted ranges for `MaxLineVoltage`, `TrackGauge`, `OverheadWireHeight`, and `SpeedLimit`.
- Identify the valid external resources and ranges for the rule-set, signal-set, and gantry-set fields.
- Separate original records from later Open Rails extensions and producer-specific route metadata.
- Test missing or mismatched route databases and alternate `FileName` values in MSTS and the Route Editor.

## Sources

- TSRE5 [`Trk.h`](https://github.com/GokuMK/TSRE5/blob/master/Trk.h) and [`Trk.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Trk.cpp): independent route-definition reader/writer evidence.
- FTS [`RouteFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/RouteFile.cs) and Open Rails [`RouteFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats/Msts/RouteFile.cs): derived `Tr_RouteFile` parsing and implementation extensions.
- Jim Ward, [*Explaining MSTS' Route Folder Structure*](https://trainsimulator.org/steam4me/tutorials/rt_fold.html): community documentation for route directories and related files.
- Michael Vone, *Step-by-Step Guide to Building Routes for Microsoft Train Simulator*: community route-building documentation recorded in the [[MSTS research source register|MSTS-Research-Sources]].

See [[MSTS content|MSTS-Content]] for the documentation roadmap and [[MSTS-Track-Sections]] for the section and shape indices referenced by route databases.
