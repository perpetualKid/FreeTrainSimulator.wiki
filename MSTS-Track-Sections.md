# Track section database (`tsection.dat`)

`tsection.dat` assigns numeric indices to reusable track geometry and to the shapes whose paths are built from that geometry. The [[track database|MSTS-Track-Database]] stores these indices rather than repeating each section's radius, angle, length, or shape filename. A route therefore cannot be interpreted or edited safely without the compatible track-section definitions.

The name covers two related but different MSTS files:

- `GLOBAL/tsection.dat` defines installation-wide `TrackSection` geometry and `TrackShape` paths.
- `ROUTES/<route>/tsection.dat`, when present, records route-specific dynamic-track sections and the `TrackPath` assembled from them.

Open Rails adds a third use: an `OpenRails/tsection.dat` file can include the global file and add or replace ordinary section and shape definitions for one route. That overlay is an Open Rails extension, not evidence that the original MSTS Route Editor supported the same packaging.

**On this page**

- **File grammars:** [Serialization and file roles](#serialization-and-file-roles) · [Global track sections](#global-track-sections) · [Global track shapes](#global-track-shapes) · [Route dynamic track](#route-dynamic-track)
- **Compatibility:** [Index resolution and compatibility](#index-resolution-and-compatibility) · [Open Rails route overlay](#open-rails-route-overlay)
- **Preservation:** [Validation](#validation-checklist) · [Implementation evidence](#implementation-evidence) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization and file roles

Both files use the [[Kuju structured file format|MSTS-Kuju-Format]]. FTS expects the route-root dynamic-track file to have the text signature `SIMISA@@@@@@@@@@JINX0T0t______`. Global files are normally structured text as well; community-maintained editions also make extensive use of `_INFO` and `_Skip` blocks for build and authorship notes. See [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]] for the shared distinction between source values, field-specific angle units, and normalized geometry.

A simplified global outline is:

```text
TrackSections ( table-bound
    TrackSection ( section-index
        SectionSize ( gauge length )
    )
    TrackSection ( section-index
        SectionCurve ( radius angle-degrees )
    )
)
TrackShapes ( table-bound
    TrackShape ( shape-index
        FileName ( shape-file.s )
        NumPaths ( path-count )
        SectionIdx ( section-count x y z angle section-index ... )
    )
)
```

The leading values in `TrackSections` and `TrackShapes` are often `40000` in extended files. Implementations use them as table bounds or allocation markers, while individual entries carry their own IDs. They must not be assumed to equal the number of records present. `_Skip` blocks and deliberately absent IDs also make positional counting unsafe.

## Global track sections

A `TrackSection` defines center-line geometry independently of any particular 3D model.

| Record | Serialized fields | Meaning |
| --- | --- | --- |
| `TrackSection` | section index | Key referenced by shape paths, TDB vector sections, and dynamic track. |
| `SectionSize` | gauge, length | Straight section. FTS reads both values as distances and defaults the gauge to 1.5 m if no size record supplies it. |
| `SectionCurve` | radius, angle | Curved section. FTS reads radius as a distance and angle in degrees. Arc length is $r\lvert\theta\rvert$, with $\theta$ converted to radians. |

The global form places `SectionSize` or `SectionCurve` inside the indexed `TrackSection` block. A section should normally describe one straight or curved geometry. Tokens such as `SectionFlags` and `SectionSkew` occur in the shared vocabulary, but their serialized semantics and MSTS behavior are not yet established here.

Section indices are identifiers, not array positions inferred from file order. A missing referenced index is a broken dependency even when the surrounding table bound is large enough to contain it.

## Global track shapes

A `TrackShape` associates a numeric shape index with a 3D shape file and one or more traversable paths through that shape.

| Record | Meaning |
| --- | --- |
| `FileName` | Shape file, normally resolved from `GLOBAL/SHAPES`. |
| `NumPaths` | Number of following `SectionIdx` path records. |
| `SectionIdx` | One path's section count, start offset, angular offset, and ordered section indices. |
| `MainRoute` | Preferred path of a multi-path shape, especially a junction. Exact numbering conventions need corpus verification. |
| `ClearanceDist` | Clearance distance read by FTS; the original MSTS use still needs primary or experimental evidence. |
| `TunnelShape` | Marks a tunnel shape. |
| `RoadShape` | Marks a road rather than rail shape. |
| `CrossoverShape`, `XoverPts`, `XoverPt` | Describe crossover-specific geometry; detailed field semantics remain to be documented. |
| `ManualJunctionShape` | Marks a manually operated junction shape; exact MSTS behavior remains to be verified. |

Track-shape filenames and global/route ownership contexts follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

The positional grammar of a global path is:

```text
SectionIdx ( section-count offset-x offset-y offset-z angular-offset
    section-index-1 ... section-index-N
)
```

The section list is ordered. A straight shape commonly has one path containing one section; switches, crossings, parallel track, turntables, and other compound shapes can have several paths or several sections per path. `NumPaths` should match the number of `SectionIdx` records, and each `section-count` should match the number of section indices that follow it.

FTS converts the serialized offset into its internal coordinate convention by negating the third component. This proves that the field is coordinate-system-sensitive; it does not by itself establish a universal sign convention for other tools.

## Route dynamic track

The MSTS route-root file uses a different `TrackSection` layout. Its records mirror the geometry stored with `Dyntrack` objects in world files:

```text
SIMISA@@@@@@@@@@JINX0T0t______

TrackSections ( table-bound-or-record-total
    TrackSection (
        SectionCurve ( curved-flag ) section-index parameter-1 parameter-2
    )
)
SectionIdx ( table-bound-or-record-total
    TrackPath ( dynamic-shape-index section-count section-index ... )
)
```

For this route form:

- `curved-flag = 0`: `parameter-1` is straight length in metres and `parameter-2` is zero;
- nonzero `curved-flag`: `parameter-1` is arc angle in radians and `parameter-2` is radius in metres;
- `TrackPath` maps the dynamic shape index used by the world object and TDB to an ordered list of route section indices.

MSTS dynamic-track world objects contain five `TrackSection` slots. The route file supplies stable IDs for the non-empty geometries and the path assembled from them. FTS and TSRE5 both parse this route grammar independently, including radians in the curved form, which corroborates the field interpretation.

The leading integer in each route collection should be preserved rather than normalized blindly. Existing implementations label or produce it differently, and malformed or historically edited files are common. Consumers should enumerate the actual records, validate their IDs, and retain the original value for lossless round trips until its producer-specific rules are established experimentally.

### Observed route collection headers

Two read-only route copies demonstrate that the leading values are not safely interchangeable with observed record counts. In SCE, `TrackSections ( 882 ... )` contains 569 `TrackSection` records, while `SectionIdx ( 241 ... )` contains 232 `TrackPath` records. In FCP2022, the corresponding values are 1,088 versus 548 and 535 versus 534. The actual IDs are unique within each of these two sampled collections. These counts are local corpus observations, not proof that the header means an allocation bound or that the discrepancies are valid in every MSTS/Route Editor version. Keep the declared integer, actual cardinality, and explicit IDs separate.

One independent editor implementation illustrates a possible producer convention. At TSRE5 commit [`af99c14`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TSectionDAT.cpp), `saveRouteToStream` writes each leading value from the difference between route and global index limits, then emits only non-null entries in that range. Sparse ID ranges can therefore produce a header larger than the serialized child count. The same reader stores section and shape records at their explicit ID slots, so a duplicate ID replaces the earlier in-memory slot in that TSRE5 implementation. This is implementation evidence only: the sampled routes' producers are unknown, and it does not establish original MSTS or Route Editor behavior.

Two small local test-route copies contain `TrackSections`/`SectionIdx` blocks with declared values but no following records. They establish an observed empty-block shape only; they do not establish that MSTS accepts such files or that an empty block has the same meaning as an absent block. Byte identities and provenance limits are in [[the research source register|MSTS-Research-Sources#car-spawner-and-track-section-corpus-evidence]].

### Local route-corpus comparison

A read-only inventory of 90 route-root `tsection.dat` files in the local collection found 84 distinct byte sequences after exact-hash deduplication. Across those unique files, the scan parsed 120,228 route `TrackSection` records and 51,705 `TrackPath` records. It found no repeated explicit section ID or dynamic path ID within a file. Six unique files had neither record type. The leading values equalled the observed child counts in 1 of 84 `TrackSections` collections and 31 of 84 `SectionIdx` collections; in every other collection they were larger. These are corpus counts, not a claim about the fields' formal meaning or MSTS acceptance.

One local `PRR_EAST_REG-2` route copy is a useful unresolved case. Its route file has 3,428 unique `TrackSection` records and 1,172 unique `TrackPath` records. Nine section references in three paths do not match an explicit section ID in that same route file:

| `TrackPath` ID | Referenced section IDs not found in route `TrackSections` |
| ---: | --- |
| 41175 | 44686 |
| 41254 | 44952, 44954, 44956 |
| 41255 | 44958, 44960, 44962, 44964, 44966 |

The adjacent local global `tsection.dat` (Build 00041) also contains none of these IDs; its identity and the route sample's hash are recorded in the [[research source register|MSTS-Research-Sources#car-spawner-and-track-section-corpus-evidence]]. The route's Open Rails overlay contains a track-shape addition but no route `TrackSection` definitions for these values. Preserve these as unresolved references in this sample, not as proof of a format violation or simulator failure; local route provenance is unauthenticated and original MSTS acceptance has not been tested.

A separate TDB cross-reference check parsed each sampled `TrVectorSections` group as fixed 16-value records and compared the second value (shape/path index) with the route's explicit `TrackPath` IDs. In SCE, 417 vector-section records used 229 of the 232 route path IDs; in FCP2022, 452 records used 403 of 534; and in `PRR_EAST_REG-2`, 2,222 records used 1,034 of 1,172. A subsequent read-only scan decoded the binary roots and top-level records of all 1,651 packed PRR world tiles. Its 1,038 `Dyntrack` records contained 1,036 distinct path IDs; none used paths 41175, 41254, or 41255. Those three paths were also absent from the PRR TDB vector-section shape values. This is evidence that the paths are not referenced through the sampled TDB and world fields, not proof that they are unused by every consumer or that the route is invalid. Decoder scope, tile identity, and provenance limits are recorded in the [[research source register|MSTS-Research-Sources#car-spawner-and-track-section-corpus-evidence]].

## Index resolution and compatibility

Three distinct references meet in `tsection.dat`:

These section and shape values are explicit external keys rather than positions inferred from record order. See [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]] for the shared distinction among indices, IDs, bounds, actual cardinality, and reference domains.

```mermaid
flowchart LR
    TDB[TDB vector section] -->|section index| GEOMETRY[TrackSection geometry]
    TDB -->|shape index| SHAPE[TrackShape or dynamic TrackPath]
    SHAPE -->|ordered section indices| GEOMETRY
    WORLD[World TrackObj or Dyntrack] -->|SectionIdx| SHAPE
```

The numeric identity is part of the content contract. Replacing a global file with one that assigns another geometry or shape to an index can make existing TDB and world records point to the wrong data. The standardized global `tsection.dat` project was created to prevent incompatible private index allocations; it allocated ID blocks and asked developers to reuse existing geometry where possible.

Its compatibility notes report three practical outcomes:

- default routes and routes using only unchanged default IDs remain compatible;
- routes whose extended definitions exist under different IDs require conversion;
- routes depending on unmerged private definitions can fail to load with the standardized global file.

The same notes warn that editing dynamic track before updating an older route can corrupt other dynamic-track sections. Their documented conversion workflow updates IDs in world files and rebuilds the TDB/RDB and item databases. This is community operational evidence, not a complete specification of MSTS's failure handling.

#### Cross-file migration evidence

A global index migration is not just a replacement of the global definition file. The same numeric domains are stored in several route files: TDB vector sections carry both geometry-section and shape indices; TDB junction nodes carry a shape index; world `TrackObj` records select global shapes; and world `Dyntrack` records carry a route-path index plus up to five inline section IDs. Route-local `TrackPath` entries, in turn, reference route-local section definitions. Keep these domains distinct even when their numeric values overlap.

TSRE5's ID-repair path at pinned commit [`af99c14`](https://github.com/GokuMK/TSRE5/tree/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf) demonstrates the cross-file scope in one independent editor implementation: it builds separate section and shape maps, adjusts route-local entries that collide with global ID ranges and their path references, then applies the maps to TDB vector-section fields and junction shapes, world `TrackObj` shape IDs, `Dyntrack` path IDs, and each non-sentinel inline section slot. This is evidence about TSRE5's conversion approach, not proof of an original MSTS migration algorithm or universal route acceptance.

The standardized database project's published [README](https://github.com/perpetualKid/tsection.dat/blob/main/README.md#how-to-use) gives a separate community workflow for conversion before dynamic-track editing: back up the global file, use its referenced ID-updating utility for affected routes, work with uncompressed world files, remove generated TDB/RDB and item-database files (and their backups), then rebuild the track database. The project warns that editing dynamic track before updating an older route can corrupt other dynamic sections. Treat these instructions as project-specific community guidance; retain the route's original files and verify the required steps for the actual tool/version rather than assuming this is an MSTS specification.

### Community standardized database project

The [perpetualKid/tsection.dat repository](https://github.com/perpetualKid/tsection.dat) is a current public home of a community-maintained standardized `GLOBAL/tsection.dat`. Its stated purpose is to reduce the incompatibility caused when each extended-track developer distributes a different installation-wide index space. The repository contains the maintained `tsection.dat` artifact and a limited `README.md` reference document; it does not claim to be an original Microsoft or Kuju specification.

The README documents the project rules and migration warnings rather than a complete file grammar. In particular, it describes:

- release installation through the repository's [Releases](https://github.com/perpetualKid/tsection.dat/releases) page, with the latest published release currently [Build 00060](https://github.com/perpetualKid/tsection.dat/releases/tag/00060), released 1 June 2024 and tagged at commit [`7ed28ba`](https://github.com/perpetualKid/tsection.dat/commit/7ed28ba6c43768811d112f17895486b8f01cfa2b);
- compatibility categories for default routes, extended sections already included in the standardized file, and extended sections absent from it;
- community allocation of ID blocks, reuse of existing geometry where possible, and submission of new section/shape entries for inclusion;
- build-number handling through `_INFO(Build nnnnn)`, including warnings for development suffixes or missing build metadata; and
- the need to update route references and rebuild related databases before editing dynamic track after an index migration.

These are community compatibility and distribution practices. They are valuable evidence for the historical problem the standardized file addresses and for preserving its release history, but they must not be recast as original MSTS rules. The current repository file is also not automatically identical to the `tsection.dat` shipped with any particular MSTS build or route package. Record the exact release or commit when comparing its IDs or entries with route content; never replace a historical file merely because a newer community build exists.

## Open Rails route overlay

Open Rails can load `ROUTES/<route>/OpenRails/tsection.dat` as a route-specific extension. The file can include the installation's global file, then repeat `TrackSections` and `TrackShapes` blocks. A repeated index replaces the included definition; a new index adds one. This allows a route to package special geometry without replacing the installation-wide global file.

This overlay grammar uses the global `TrackSection` and `TrackShape` forms, not the MSTS dynamic-track `TrackPath` form. It must therefore be handled separately from `ROUTES/<route>/tsection.dat`. Content intended for the MSTS Route Editor still needs the relevant definitions installed in its global file while editing.

FTS selects the base definitions file for a route in this order: `ROUTES/<route>/OpenRails/tsection.dat`, then `ROUTES/<route>/Global/tsection.dat`, then the installation's `GLOBAL/tsection.dat` ([`FolderStructure.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/FolderStructure.cs)). The route-local `Global` folder is retained for compatibility with content that may have used it; no original MSTS evidence for it has been recorded. The route-root dynamic-track `tsection.dat` is then loaded as a separate extension, and a duplicate index replaces the earlier definition with a warning. This is FTS lookup behavior, not an MSTS or Open Rails precedence rule.

## Validation checklist

- Load the installation-wide definitions before the MSTS route-root dynamic definitions.
- Treat section IDs, shape IDs, and dynamic shape IDs as explicit keys, not file positions.
- Verify that every TDB section index resolves to a global or route dynamic `TrackSection`.
- Verify that every TDB/world shape index resolves to a global `TrackShape` or route `TrackPath`.
- Verify `NumPaths` against the number of global `SectionIdx` records.
- Verify each path's declared section count and all referenced section IDs.
- For curves, reject or diagnose a zero radius and compute length using radians internally.
- Diagnose duplicate IDs and state which producer or compatibility mode determines replacement behavior.
- Validate TDB and world-file references together after any index migration.
- Preserve unknown records, collection header values, comments, and `_INFO` metadata during round trips.

## Implementation evidence

| Concern | Independent or derived evidence |
| --- | --- |
| Global and route loading order | TSRE5 [`TSectionDAT.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TSectionDAT.cpp); FTS [`TrackSectionModelImportHandler.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Models.Imported/ImportHandler/TrainSimulator/TrackSectionModelImportHandler.cs) |
| Global section and shape grammar | TSRE5 [`TSectionDAT.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TSectionDAT.cpp) and [`TrackShape.h`](https://github.com/GokuMK/TSRE5/blob/master/TrackShape.h); FTS [`Track.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Track.cs) |
| MSTS route dynamic grammar | TSRE5 [`TSection.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TSection.cpp) and [`TSectionDAT.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TSectionDAT.cpp); FTS [`TrackSectionsFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackSectionsFile.cs) |
| Dynamic-track world records | TSRE5 [`DynTrackObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/DynTrackObj.cpp); FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs) |
| Open Rails route overlay | Open Rails manual, [Route-specific TrackSections and TrackShapes](https://open-rails.readthedocs.io/en/latest/features-route.html#route-specific-tracksections-and-trackshapes) |

FTS retains Open Rails parser ancestry, so those two codebases constitute one derived implementation lineage. TSRE5 is used here as independent implementation evidence. Agreement between them supports the basic grammar, but original content and controlled MSTS/Route Editor tests are still needed for strictness, duplicate handling, and uncertain fields.

## Open questions

- Determine the precise meaning of the global `TrackSections` and `TrackShapes` leading values across default, standardized, and producer-specific files.
- Establish producer rules for the two route-root collection header values.
- Document `SectionFlags`, `SectionSkew`, crossover points, `MainRoute`, and `ClearanceDist` from original content and editor experiments.
- Measure MSTS behavior for missing, duplicate, and out-of-range section and shape IDs.
- Identify the exact index ranges reserved by each standardized global build and preserve its release history.
- Test route conversion and dynamic-track edits in a controlled MSTS installation, recording which files the Route Editor rewrites.
- Compare collection header values with actual records and references across more route producers; do not infer validity from a matching or mismatching count alone.

## Sources

- Standardized global `tsection.dat` project, [repository notes and releases](https://github.com/perpetualKid/tsection.dat): project purpose, compatibility warnings, build handling, ID allocation, and reuse policy.
- Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf#page=27), pages 27-31: community-researched relationships among TDB records, global sections, and dynamic track. See the [[source register|MSTS-Research-Sources]] for identity and limitations.
- Open Rails manual, [Route-specific TrackSections and TrackShapes](https://open-rails.readthedocs.io/en/latest/features-route.html#route-specific-tracksections-and-trackshapes): Open Rails overlay behavior and example grammar.
- TSRE5 and FTS source files linked in the implementation table above.

See [[MSTS content|MSTS-Content]] for the documentation roadmap.