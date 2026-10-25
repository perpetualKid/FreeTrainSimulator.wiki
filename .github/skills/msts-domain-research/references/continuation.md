# MSTS research continuation checkpoint

Last substantive research session: 13 September 2026.

## Objective

Preserve disappearing Microsoft Train Simulator domain knowledge in the FreeTrainSimulator wiki. Cover installation/content relationships, the common Kuju/SIMISA serialization family, individual file schemas, editor/runtime behavior, observed variations, and unresolved fields.

The documentation must be evidence-led. Parser code is evidence of what one implementation accepts, not a complete statement of what MSTS requires or writes.

## Workspace state

The MSTS documentation currently consists of:

- `MSTS-Content.md`: hub, content tree, evidence taxonomy, conventions, and roadmap.
- `MSTS-Research-Sources.md`: source register, local archive inventory, hashes, provenance, and research backlog.
- `MSTS-Kuju-Format.md`: SIMISA envelope, structured text, structured binary, parser layering, and contemporary conversion workflow.
- `MSTS-Coordinates-and-Identity.md`: shared tile/local spatial model, location tuple catalog, identity and index domains, orientation boundaries, normalization, and preservation rules.
- `MSTS-References-Collections-and-Graphs.md`: typed reference domains, selectors, index bases, sentinels, declared counts versus cardinality, ordering, ownership, reciprocal links, graph concepts, resolution states, and preservation rules.
- `MSTS-Track-Database.md`: TDB graph, nodes, pins, vector sections, track items, coordinates, cross-file relationships, validation, implementation map, and open questions.
- `MSTS-Track-Sections.md`: global section/shape grammar, MSTS route dynamic-track grammar, Open Rails route overlays, index compatibility, validation, and open questions.
- `MSTS-Route-Definition.md`: initial `.trk` route-definition schema, route/database relationships, implementation differences, preservation rules, and open questions.
- `MSTS-Path-Files.md`: initial `.pat` schema, `TrackPDP` coordinates, `TrPathNode` links, main/siding branches, TDB resolution, implementation flag interpretations, and open questions.
- `MSTS-Activity-Files.md`: initial `.act` orchestration schema, activity headers, player/AI service relationships, events, activity objects, and Open Rails boundaries.
- `MSTS-Service-Files.md`: initial `.srv` service schema, consist/path references, timetable fields, validation, and open questions.
- `MSTS-Traffic-Files.md`: initial `.trf` traffic schema, ordered AI-service definitions, activity/path relationships, validation, and open questions.
- `MSTS-Consist-Files.md`: initial `.con` formation schema, ordered vehicle entries, folder/name references, orientation, load data, validation, and open questions.
- `MSTS-Vehicles-Rolling-Stock.md`: initial `.eng`, `.wag`, and `.cvf` file-family boundaries, cross-file references, cab-view groups, preservation rules, and open questions.
- `MSTS-Vehicles-Rolling-Stock.md`: expanded `.eng`/`.wag`/`.cvf` coverage with common physical records, brakes and couplers, engine-specific and wagon-specific groups, cab controls, and explicit Open Rails extension boundaries.
- `MSTS-Shape-Files.md`: initial `.s`/`.sd` asset schema, indexed geometry and LOD structure, descriptor metadata, shape-consuming references, preservation boundaries, and open questions.
- `MSTS-Texture-Files.md`: initial `.ace` texture schema, container/header structure, channels, alpha, mipmaps, DXT surfaces, texture consumers, preservation boundaries, and open questions.
- `MSTS-Sound-Files.md`: initial `.sms`/`.wav`/`.ws` sound schema, streams and triggers, playback commands, RIFF/WAV payloads, world-sound placement, cross-file references, preservation boundaries, and open questions.
- `MSTS-Track-Types.md`: count-led `ttype.dat` catalog, ordered label/inside-SMS/outside-SMS tuples, numeric sound-region selection, Open Rails selectors, validation, and preservation rules.
- `MSTS-Speedpost-Configuration.md`: `speedpost.dat` set catalog, shape-face tuples, text records, temporary-restriction shapes, world/TDB copy boundaries, validation, and preservation rules.
- `MSTS-Car-Spawner-Configuration.md`: base and Open Rails `carspawn.dat` grammars, shape/length tuples, `IgnoreXRotation`, named lists, world/RDB boundaries, validation, and preservation rules.
- `MSTS-Reference-Files.md`: route-root `.ref` placement catalog, original object types and fields, selector grouping, resource-kind boundaries, TSRE5 extensions, validation, and preservation rules.
- `MSTS-Marker-Files.md`: route-root `.mkr` guide-marker grammar, exact envelope, decimal-degree coordinates, category flags, geographic conversion boundary, validation, and preservation rules.
- `MSTS-Validation-Experiments.md`: reproducible static and controlled-runtime validation protocol, route/world and track-item experiment matrices, result template, and current absence of claimed MSTS execution results.
- `MSTS-World-Files.md`: tile filenames, object identity and placement, static and dynamic track objects, TDB consistency, Open Rails overlays, validation, and open questions.
- `_Sidebar.md`: MSTS domain-knowledge navigation.

Inspect current status before editing and do not revert changes not made for the active task.

## Documentation architecture

Use three layers:

1. Content layout and relationships.
2. Shared foundations, including Kuju/SIMISA/STF serialization, coordinates, identity, units, and reusable reference concepts.
3. File-specific schemas, beginning with `.tdb`.

For schema pages include purpose/location, encodings, root grammar, record inventory, field order/types/units/defaults, index spaces, cross-file references, invariants, variants, implementation differences, open questions, and provenance.

## Evidence model

Use the evidence classes defined in `MSTS-Content.md`:

- primary documentation;
- observed content;
- experimental behavior;
- independent implementation;
- derived implementation;
- community documentation;
- inference.

FTS and Open Rails share parser ancestry and should normally be treated as one derived lineage. TSRE5 is a useful independent implementation candidate. Agreement between independent evidence classes is stronger than agreement between copied parsers.

When sources disagree, publish the conflict. Mark inferred meanings and state how they could be tested.

## Local document archive

Read-only location placeholder: `<MSTS_DOCS_ROOT>`.

Resolve the placeholder at runtime, in this order:

1. read the `MSTS_DOCS_ROOT` environment variable;
2. consult repository-local memory, when available;
3. ask the user for the archive location.

The resolved path is private machine configuration. Use it only for the current execution and never persist it in tracked files, command examples, logs intended for publication, or wiki citations.

Inventory at the checkpoint:

- 41 files total;
- 29 legacy Word `.doc` files;
- 11 PDFs;
- one `XNA.chm` file.

The Word collection is mostly dated May or September 2001 and covers binary conversion, shapes, textures, route construction, track and terrain, marker/reference files, rolling stock, cabs, signals, speedposts, hazards, pickups, level crossings, and the activity unpackager. Its grouping is consistent with Train Simulator Editors & Tools material, but publisher/distribution provenance is not yet proven.

The complete verified PDF metadata is in `MSTS-Research-Sources.md`. Important identities include:

- Stephen Dearne/SDTrains, *A TDB Primer*, v1.2, 45 pages.
- Michael Vone, *Step-by-Step Guide to Building Routes for Microsoft Train Simulator*, 388 pages.
- Joseph Hoevet, *A Guide to Programming Signals for Microsoft Train Simulator*, Parts 1 and 2, 20 and 28 pages.
- Abacus, *Train Sim Modeler Manual*, 282 pages.
- Open Rails Team, *Open Rails Manual*, release 1.3.1-beta, 243 pages.

## Verified source findings

### TDB Primer

The local `TDB Primer v1.2.pdf` is byte-identical to the public UKTrainSim preservation copy:

- bytes: `2135410`;
- SHA-256: `2BC917256EC4B5ED4B92B266633E501643BDFE615222BE3FE08F2D474CD8FEF7`;
- public copy: `https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf`.

The title page identifies Stephen Dearne/SDTrains. An earlier working attribution to Tony Formoso was wrong and has been corrected. The embedded author field says only `steve`; title-page evidence is stronger.

Useful page groups:

- pages 1-3: authorship, contents, scope, and the statement that TDB syntax rules were not published with MSTS documentation;
- pages 4-8: minimal track example comparing TDB and world-file records;
- pages 21-25: junction, crossover, pins, and `TrItemTable` examples;
- pages 27-31: track items and `tsection.dat` relationships;
- pages 36-45: signal repair and Route Editor TDB rebuild observations.

The primer is community experimentation, not an official or complete schema. It does not resolve all vector-section flags or enumerate every track-item type.

### Binary conversion note

Local file: `How to convert files to binary format.doc`.

- bytes: `25088`;
- SHA-256: `E48DEAE1E7AED982D41B8A5C01F6D45C31CD3140166CA6713FD07928F94BE667`.

Its contents establish the supplied authoring workflow:

- authoring tools generally wrote editable text data;
- world (`.w`) and shape (`.s`) files could be converted for smaller/faster distribution;
- source text should be retained for editing and archival;
- `ffeditc` automatically identified and converted one file at a time;
- conversion input was Unicode in this workflow;
- `Conv3DS` shape output was ASCII and `txt2uni` converted it to Unicode.

No stable public copy was found. Publisher provenance remains unverified, so cite it as a preserved Train Simulator authoring note, not definitively as Microsoft/Kuju documentation.

### Other hashed Word sources

- `Laying Track and Terrain.doc`: `9AFF19AD615D0A34A447D8ADB0A5C0C726047BC4E9662A22C5FEB018FE347ADA`.
- `Eng_and_wag_file_reference_guidev2.doc`: `A5A575A0CD213CF0F2C5CB50E8F0AA7C032858120AAA5E5D809336F6ECA4FB2B`.
- `How to write shape data files.doc`: `417EE5ED7D5D21A9E9E152552D7266D8D6284ED17E4D85A2EA1A9F831B61566D`.
- `How to Make a Car Spawner .doc`: 23,040 bytes, `F25B46A061BFD23B260D330BB7F3136F0B3E740F12496D18DA1BE031BB43DDF9`.
- `How to write a speedpost_dat file.doc`: 26,624 bytes, `4F0BA0D9A532CBAECCE75EEB6F117E1F42EE261ADDF2E8212384A1857906A880`.
- `How to write a ref file.doc`: 36,864 bytes, `F6CDA967CAB49DB53DDA318CF83986A964F303504AB777EA8A6C3B478F4AF116`.
- `How to Create Marker Files.doc`: 20,992 bytes, `C4C5B950EB412659F19BC69275AAF39EF25FA2F6D10C000F802938C0682D789F`.

The `.ref` and `.mkr` notes were extracted read-only through Word COM. Their title, content, byte size, and hash are now registered; author, date, publisher, distribution provenance, and stable public copies remain unresolved. The car-spawner and speedpost note text was not successfully extracted in its latest batch.

See the source register for their extracted scope and preservation status.

## Public sources already identified

- FTS repository: `https://github.com/perpetualKid/FreeTrainSimulator`.
- Open Rails repository: `https://github.com/openrails/openrails`.
- TSRE5: `https://github.com/GokuMK/TSRE5`.
- Standardized global `tsection.dat`: `https://github.com/perpetualKid/tsection.dat`.
- Open Rails compatibility documentation: `https://open-rails.readthedocs.io/en/latest/compatibility.html`.
- Steam4me route-folder tutorials preserved at `https://trainsimulator.org/steam4me/tutorials/`.
- UKTrainSim archive copy of the TDB Primer, listed above.

### Standardized global `tsection.dat` repository

The public repository `https://github.com/perpetualKid/tsection.dat` is the current community-maintained home for the standardized global database. Direct inspection on 23 August 2026 found `README.md`, `tsection.dat`, `.gitattributes`, and `LICENSE` on `main`; the README is a limited reference document, not an official MSTS/Kuju specification. It explains the project's purpose, compatibility warnings, ID-block allocation and reuse practices, build checks through `_INFO(Build nnnnn)`, and dynamic-track migration guidance.

The repository publishes ten visible releases, builds `00041` through `00060`. Build `00060` is the latest listed release, dated 1 June 2024 and associated with tag `00060` and commit `7ed28ba6c43768811d112f17895486b8f01cfa2b`. The repository's `LICENSE` identifies CC0 1.0 Universal. The current repository file must not be treated as byte-identical to the global file from any historical MSTS installation; exact build ancestry and per-release ID inventories remain open work. Cite an immutable release or commit when making an entry-level compatibility comparison.

Exact-title searches did not locate public mirrors of the foundational 2001 Word notes in FTS, Open Rails, or TSRE5. Do not claim that no mirror exists; only that none has yet been verified.

## Technical findings captured so far

- Kuju format is a serialization family, not one schema.
- The reusable layers are envelope/encoding/compression, block serialization, file schema, and domain model.
- Common content exists as structured text and structured binary; compressed SIMISA content also exists.
- `.tdb` contains a one-based track-node graph and a zero-based heterogeneous track-item table.
- Vector sections refer to section/shape definitions in global and route `tsection.dat` and cross-reference world tiles/object UIDs.
- Global `tsection.dat` defines indexed straight/curved geometry and shape paths; collection header values are not safely interpreted as record counts.
- MSTS route-root `tsection.dat` uses a distinct dynamic-track grammar: inline `SectionCurve` records plus `SectionIdx/TrackPath` compositions.
- Open Rails route-local section/shape overlays are an extension and must be distinguished from the MSTS route-root dynamic-track file.
- A route `.trk` file uses a `Tr_RouteFile` root to carry route identity, display metadata, start-position data, environment selections, and route defaults; its `FileName` supplies the base name for related databases in the examined implementations.
- FTS/Open Rails and TSRE5 independently parse `RouteStart` as `(tile-x tile-z local-x local-z)` with no serialized elevation or orientation value. Their use of that location at startup remains implementation or experimental behavior.
- The `.trk` `Environment` block maps four seasons and three weather states through 12 named entries. FTS/Open Rails expects 12 key/block pairs, while TSRE5 reads a name-keyed map and writes the fixed set; preservation tooling must retain unknown, duplicate, missing, and reordered entries.
- TSRE5 corroborates the serialized presence of `Mountains`, rule-set selectors, `SignalSet`, `GantrySet`, `Era`, `TerrainErrorScale`, `TempRestrictedSpeed`, `GravityScale`, `DerailScale`, and historically spelled `TimetableTollerance`, but does not settle their original MSTS semantics. Its current writer appears to emit the electrification value for `Mountains`, so writer output is not authoritative for that field.
- FTS/Open Rails and TSRE5 independently expose the broad `.trk` structure, but differ in numeric storage, unit conversion, and `Electrified` handling. These differences do not establish original MSTS semantics.
- `_OpenRails` and other route-definition extensions must be preserved separately from the original MSTS field set.
- Section and shape IDs are installation/content contracts. Changing their assignments requires coordinated world/TDB updates and may require database rebuilds.
- World files provide visible object placement; TDB geometry and world placement can diverge and must be validated together.
- World filenames encode signed X and Z tile coordinates as `w+000000-000000.w`; ordinary world tiles are 2048 metres square.
- A world object's scalar `UiD` is tile-local. Cross-file identity is `(world tile, UiD)` and is distinct from the TDB node's compound 12-field `UiD` record.
- `TrackObj.SectionIdx` selects a global track shape; `Dyntrack.SectionIdx` selects a route dynamic `TrackPath`, while each of its five inline section IDs selects route geometry.
- Multiple TDB vector sections can reference one compound world track object. Do not enforce a one-to-one relationship.
- Repeated `JNodePosn` records occur. TSRE5 retains them as a list, while the current FTS model retains only one; preservation tooling should not collapse them.
- FTS and TSRE5 negate Z when converting MSTS positions and quaternions to their internal graphics coordinates. Preserve raw serialized values separately from runtime transforms.
- Path files contain `TrackPDP` coordinate/flag records and `TrPathNode` links. `fromPDP` indexes the same file's point collection, while `next-main-node` and `next-siding-node` traverse the path-node collection; `0xFFFFFFFF` is used as the no-next-node sentinel in the examined derived lineage.
- Path-point and path-node flag meanings remain partly unresolved. FTS/Open Rails interpret several low-order bits and the upper 16 bits of `path-flags`, but shared parser ancestry and editor comments do not establish original MSTS semantics.
- Path points are spatial anchors resolved against the route TDB, not world-object UIDs. Preserve unresolved points and branch links rather than flattening or deleting them.
- Activities are orchestration records that connect a route, player service, optional AI traffic, paths, consists, events, and activity objects. The `.act` header and file block are broadly corroborated by Open Rails and TSRE5, but event semantics and many defaults remain unresolved.
- Services define consist/path/timetable data and traffic files define ordered AI-service collections. Keep `.srv` and `.trf` as separate reusable schemas rather than flattening them into activities.
- Open Rails `ORTS` activity records and richer event behavior are extensions; parser support does not establish original MSTS support.
- Consists assemble ordered engine, wagon, and EOT definitions by folder/name and are distinct from reusable vehicle physics files. Engine/control definitions can reference cab-view files; wagon definitions can carry interior and freight-animation data.
- The rolling-stock reference guide and current implementations support the file-family boundary, but detailed `.eng`, `.wag`, and `.cvf` parameter grammars, units, defaults, and original editor behavior remain open.
- Rolling-stock definitions share identity, shape, sound, dimension, mass, brake, coupler, light, and animation groups; engine category selects steam, diesel, electric, or control-specific records, while wagons add freight, interior, and load-related groups.
- Cab-view `Position` and `Direction` collections are index-paired in the examined implementations; `CabViewControls` contains type-specific gauges and displays. Preserve viewpoint order, controls, unknown fields, and raw references.
- Shape files contain indexed geometry, material/state arrays, transformation hierarchies, LOD distance levels, subobjects, primitives, and optional animation data; `.sd` files are optional descriptor metadata. Preserve array order and indices during round trips.
- Shape descriptors expose detail, alternative-texture, snapping, obstruction, bounding-box, and optional sound/animation records. Visual obstruction, descriptor bounds, shape volumes, and physical collision remain separate unresolved concepts.
- ACE textures combine a SIMISA envelope with binary image data. Implementations expose channel-based and raw surfaces, BGR/BGRA formats, DXT1/DXT3/DXT5 compression, and optional mipmaps; preserve header bytes, raw format codes, channel records, and serialized levels.
- Texture lookup is context-dependent across shape `ImageNames`, world forest/transfer/speedpost records, route and environment directories, terrain textures, and cab views. Seasonal precedence and the complete alternative-texture flag map remain unresolved.
- Sound assets separate `.sms` playback definitions from RIFF/WAV audio payloads; `.ws` is a separate world-sound schema. Preserve stream/trigger order, raw event numbers, commands, WAV chunks, cue points, and world/TDB sound-region links.
- FTS/Open Rails provide derived sound-parser/runtime evidence while TSRE5 independently supports sound-region editing. Original trigger numbering, codec strictness, cue-point release behavior, and `.ws` semantics remain unresolved.
- Experimental validation is now documented separately from schema claims. Static checks can establish counts, indices, reciprocal links, and unresolved references; MSTS/Route Editor behavior requires a controlled version, one-variable change, output hashes, and captured rewrites or runtime results.
- User-supplied inventory confirms an `SCE` route anchor with `SCE.trk`, `SCE.tdb`, and `SCE.rdb`. This is filename-presence evidence only; no static integrity or runtime result has been claimed, and the private source path is intentionally omitted.
- Open Rails same-named files under `WORLD/OpenRails` modify base objects by matching UID and compatible type; this is not original MSTS behavior.
- A TDB `SignalItem` contains common `TrItemId`, `TrItemSData`, and `TrItemRData` records plus `TrSignalType(flags, direction, rotation, subtype)` and optional counted `TrSignalDir` junction links.
- TDB `TrSignalDir` has four integer fields: junction node and path selector are supported by independent and derived implementations; the second and fourth fields remain unresolved and must be retained.
- `.tit` uses six-value `TrSignalRDir` records where `.tdb` uses node-based `TrSignalDir`; do not merge these grammars.
- One world `Signal` can represent a multi-head mast. `SignalSubObj` enables all shape parts, while `SignalUnits` contains only enabled heads and maps each subobject index to a database/item pair.
- Each world signal head normally links to one TDB `SignalItem`; decorative enabled subobjects influence head flags but do not receive `SignalUnit` records.
- Platforms and sidings are represented by two TDB endpoint items plus one world object carrying two `TrItemId(database-id, item-id)` records.
- `PlatformTrItemData` and `SidingTrItemData` each contain hexadecimal endpoint flags and the reciprocal endpoint's zero-based item ID.
- Platform name, station, minimum waiting time, and passenger count are serialized on both platform endpoints; siding name is serialized on both siding endpoints. Diagnose disagreement without discarding either copy.
- TSRE5 interprets TDB endpoint flag bit 0 as disabled and world `PlatformData`/`SidingData` bits 1 and 2 as left/right side. Other bits and original MSTS defaults remain unresolved.
- TSRE5's `0xFFFF0000` value on a newly created second endpoint is implementation authoring behavior, not an established MSTS requirement.
- `SpeedPostItem.SpeedpostTrItemData` is variable-length: flags come first, angle comes last, non-resume types normally include a speed or milepost-distance value, and flag bit 4 adds a displayed-number value.
- Speedpost flag bits 1-0 select milepost (`00`), warning (`01`), speed-limit sign (`10`), or resume (`11`). Implementations also support passenger, freight, unit, alternate-number, and decimal-display flags; bit 2 and the original scope of bit 3 remain unresolved.
- One world `Speedpost` stores digit texture, counted four-value text-face tuples, three-value text sizing, and repeatable `TrItemId` links. Sign-face count and linked-track count are independent.
- Ordinary speedpost links select database 0 and identify TDB `SpeedPostItem` records. TSRE5 requires linked rail items to share one subtype and propagates speed, number, unit, train class, and angle while editing multi-track objects.
- Route `speedpost.dat` supplies authoring families for speed, warning, resume, and milepost shapes and text rendering. Editors copy selected values into each world object; it is not the per-location TDB state.
- `LevelCrItem` has only common track-item location records. The same grammar occurs in the rail TDB and road RDB; database ownership is supplied by the containing file and selected by the world link.
- A world `LevelCr` contains `LevelCrParameters` (two values), `CrashProbability` (one numeric value), `LevelCrData` (flags plus an unresolved count), `LevelCrTiming` (three values), and repeatable `TrItemId(database-id, item-id)` records.
- Level-crossing selector 0 identifies a TDB `LevelCrItem`; selector 1 identifies an RDB `LevelCrItem`. Preserve every selector, item ID, and occurrence independently.
- TSRE5 authors one rail and one road item per detected intersection, stores the intersection count as the second `LevelCrData` value, and writes grouped rail links followed by road links. This is independent implementation evidence, not a fixed MSTS cardinality or ordering rule.
- FTS/Open Rails and TSRE5 interpret `LevelCrData` bit 0 as invisible and bits 1 plus 2 together as a silent convention. Individual meanings of bits 1 and 2 and all remaining bits are unresolved.
- The implementations name `LevelCrTiming` values initial warning, serious warning, and animation time. Their exact units and state-machine semantics remain unverified.
- FTS/Open Rails parse `CrashProbability` as an integer while TSRE5 stores and writes a float. Preserve the original numeric token until original-content or experimental evidence resolves the accepted type and scale.
- Route `ttype.dat` is a count-led ordered catalog of `TrackType ( label inside-sms outside-sms )` tuples in the examined FTS/Open Rails parser. TSRE5 independently corroborates the tuple and assigns zero-based IDs by encounter order; original lookup precedence and mismatch behavior remain unresolved.
- World `SoundregionTrackType` and TDB `TrItemSRData` select the track-type catalog numerically in the examined implementations. Reordering entries can therefore change existing selector meanings; labels are not established as unique runtime keys.
- Route `speedpost.dat` uses a `Speedpost_Set_Count` container with repeated `Speedpost_Set` definitions plus temporary-restriction shape references. Each shape family carries a filename, face count, and four values per face; TSRE5 treats the fourth source value as degrees and converts it to radians for copied world state.
- A selected speedpost definition is copied into the world object's filename, face tuples, digit texture, and text-size triple. Per-location speed, displayed number, packed options, and angle remain in linked TDB `SpeedPostItem` records.
- Base route `carspawn.dat` is count-led and contains ordered `CarSpawnerItem ( shape-file vehicle-length )` records. The FTS/Open Rails parser warns on count mismatch and omits missing shapes from its runtime list; preservation tooling must retain both mismatched counts and unresolved entries.
- `OpenRails/carspawn.dat` adds counted `CarSpawnerList` blocks with `ListName`, an item count, optional `IgnoreXRotation`, and repeated items. World `ORTSListName` selects a named list; the named-list file, selector, and list-zero fallback are Open Rails behavior.
- The private archive scan did not locate a dedicated level-crossing source during this slice. Do not infer primary-era corroboration from the collection overview alone.
- `CrossoverItem` contains the common location records plus `CrossoverTrItemData ( linked-item-id shape-id )`. Open Rails also accepts common `TrItemPData`; preserve it when present even though the current FTS model omits it.
- A crossover is represented by two TDB items. Each item is owned by one vector node through `TrItemRef`, and each first `CrossoverTrItemData` value identifies the other zero-based track-item ID. TSRE5 creates and validates the reciprocal backlink and offsets this value by the track-item offset during database merges.
- The inherited FTS/Open Rails parser names the first crossover value `TrackNode`, but its lineage does not use the value to index `TrackNodes`. This label conflicts with TSRE5's creation, merge, and validation behavior and must not be presented as the field semantic.
- The second crossover value is a `TrackShape` index in `tsection.dat`. TSRE5 passes the placed shape index to both members; for `CrossOverShape` definitions it transforms each `XoverPts` coordinate and creates a pair only when that point resolves to exactly two nearby vector-node positions.
- The TDB Primer pages 21-25 provide community-observed crossover, `TrItemTable`, and `TrItemRef` examples that corroborate the two-member structure and graph ownership. They are not an official field specification.
- Crossovers have no expected world-object owner in the examined evidence. TSRE5 diagnoses world `TrItemId` references to crossover items as erroneous. Preserve unexpected links and malformed pairs for inspection rather than deleting or normalizing them during validation.
- `PickupItem` uses the common location records plus `PickupTrItemData ( current-quantity flags )` in Open Rails and TSRE5. TSRE5 edits the first value as current content; the hexadecimal second value remains unresolved. The current FTS item model omits this block and `TrItemPData`, so preservation tooling must not follow that lossy subset.
- World `Pickup` records contain two-value `SpeedRange`, `PickupType`, `PickupAnimData`, and `PickupCapacity` records plus repeatable `TrItemId` links. Open Rails interprets speed range as metres per second and converts capacity values from pounds; TSRE5 treats the second pickup-type value 1 as infinite supply. These units and option semantics remain implementation-derived pending primary or experimental confirmation.
- TDB `HazzardItem` preserves the historical spelling and has no type-specific payload in the examined implementations. The corresponding world token is `Hazard` and normally links to one rail item.
- `SoundRegionItem` contains `TrItemSRData ( value-1 track-type rotation )`. TSRE5 initializes the unresolved first value to zero, mirrors the second value to world `SoundregionTrackType`, and uses the third as rotation. One world `Soundregion` can carry repeated links to items on several vector nodes.
- The current FTS/Open Rails world parsers examined do not model `Soundregion`; TSRE5 is the only complete implementation evidence currently recorded for that cross-file contract. Do not turn its authoring search distance, defaults, or link cardinality into MSTS grammar requirements.
- `EmptyItem` is ID-only in both TDB and RDB. TSRE5 converts deleted items to empty slots, removes graph references, and can reuse their IDs. Empty slots should have no vector-node or world owners and must not be compacted without coordinated reference rewriting.
- `CarSpawnerItem` belongs to the RDB and contains only common `TrItemId`, `TrItemSData`, and `TrItemRData` records in the examined FTS and TSRE5 parsers/writers. `CarSpawnerTrItemData` appears in token tables but has no recovered parser, writer, or semantic use; token presence is not grammar evidence.
- A normal world `CarSpawner` owns two ordered RDB endpoints through `TrItemId ( 1 item-id )` records. The first is the start and the second is the destination in the examined runtimes; FTS follows the connected road graph and reverses traversal only when needed to find that route.
- TSRE5 creates the endpoint pair through shared platform/siding code and stores reciprocal IDs in memory, but does not serialize them for `CarSpawnerItem`. Do not synthesize a reciprocal type-specific block from that implementation detail.
- World `CarFrequency` and `CarAvSpeed` default to 5 and 20 in FTS/Open Rails and TSRE5. The derived runtime treats them as a mean interval in seconds and average speed in metres per second, with randomized actual values. These units and defaults remain implementation-derived.
- Route-root `carspawn.dat` is one counted default list of `CarSpawnerItem ( shape-file vehicle-length )` records. FTS parses the second value as distance and uses it as vehicle length; preserve the count, order, numeric token, optional `IgnoreXRotation`, unknown children, and missing-shape references.
- `OpenRails/carspawn.dat`, `CarSpawnerList`, `ListName`, and world `ORTSListName` are Open Rails named-list behavior. Unknown names fall back to list zero in the examined runtime; that fallback is not an MSTS serialization default.
- A route-root `.ref` file is a count-free Route Editor placement catalog conventionally named from `.trk` `FileName`. The primary note documents `Class`, `Description`, and `FileName`, case-insensitive selector grouping, and `Static`, `CollideObject`, `Pickup`, `LevelCr`, `Hazard`, and `Transfer`; its prose inconsistently calls this five class types.
- `.ref` `FileName` changes target kind by top-level type: normally a shape, but a hazard definition for `Hazard` and an ACE texture for `Transfer`. Catalog entries remain separate from placed world objects.
- TSRE5 independently accepts arbitrary `.ref` top-level types, multiple filenames, `Align`, `SelectionMethod`, random rotation/translation ranges, and include/comment/skip records. Its writer drops primary-note fields it does not parse, including `Anim`, `Shadow`, and `PickupType`; do not use it as a lossless round-trip model.
- Route-root `.mkr` uses exact envelope `SIMISA@@@@@@@@@@JINX0I0t______` and count-free `Marker ( longitude latitude label category )` records. Coordinates are longitude-first decimal degrees; categories are numeric `0`, `1`, or `2` without fixed feature semantics in the primary note.
- TSRE5 converts marker latitude/longitude through the MSTS Interrupted Goode Homolosine projection to tile/local editor coordinates. The degree-to-radian conversion is internal; do not document source values as radians or replace their lexical forms with projected values.
- The primary-era car-spawner note could not be recovered during this slice, so no primary claim was inferred from the archive inventory.
- `Static`, `CollideObject`, and `Gantry` share the common placed-shape payload in FTS/Open Rails and TSRE5, but their distinct top-level tokens must be preserved. Shared implementation classes do not prove identical MSTS semantics.
- TSRE5 independently parses and writes `CollideFlags` plus optional `CollideFunction` for `CollideObject`; it treats `CollideFlags` bit 1 (`0x2`) as disabling collision and distinguishes function 1 from other enabled values. FTS/Open Rails currently skips both fields through its static-object parser, so their omission there is a coverage gap.
- No gantry-specific world child record was found in either examined lineage. TSRE5 round-trips `Gantry` through its static-shape class; FTS/Open Rails has an explicit TODO for specialized handling. This does not establish that MSTS gives gantries no special semantics, and route `gantry.dat` remains a separate schema.
- `Forest` contains `TreeTexture` string, two-value `ScaleRange`, two-value `Area`, scalar integer `Population`, and two-value `TreeSize`, plus common placement fields. FTS/Open Rails and TSRE5 agree on this child inventory and use `Area` and `TreeSize` as world dimensions; only FTS/Open Rails applies the scale range in the examined renderer.
- FTS/Open Rails labels a forest with absent `TreeTexture` as `IsYard` and suppresses ordinary forest rendering. TSRE5 preserves the omission as an empty texture and can write it back. Treat the textureless variant and the term yard as implementation evidence until original MSTS behavior is confirmed.
- `Transfer` contains scalar `Width`, scalar `Height`, texture-valued `FileName`, and common placement fields. Both lineages render width and height as the horizontal dimensions of a rotated terrain-following rectangle, supporting metres as their runtime interpretation; the misleading `Height` name is not vertical elevation in those implementations.
- TSRE5's new-transfer defaults of 10 by 10 with `shadwrct.ace` are editor behavior. FTS/Open Rails leaves omitted dimensions at zero. Preserve omission, explicit zero, and producer defaults separately.
- The private primary-document archive was not configured during this slice, so the scenery/forest/transfer findings remain implementation-supported and require original-content or controlled MSTS confirmation.
- Several `TrVectorSection` flags and consumed/reserved fields remain uncertain.
- Tolerant FTS/Open Rails parsing does not prove equivalent MSTS/editor tolerance.

## Tooling that worked

### Legacy Word documents

Use Word COM only if Word is already available. Set `Visible = $false`, `DisplayAlerts = 0`, and `AutomationSecurity = 3`; open with `ReadOnly = $true`. Read `Content.Text` and `ComputeStatistics(2)`. Close every document without saving and quit Word in `finally`. Never terminate a visible Word process.

### PDFs

Do not use Word PDF import; it hung during this research. A temporary `pypdf` installation worked:

```powershell
$target = Join-Path $env:TEMP 'fts-pypdf'
py -m pip install --quiet --disable-pip-version-check --target $target pypdf
$env:PYTHONPATH = $target
# Run read-only extraction.
Remove-Item -LiteralPath $target -Recurse -Force
Remove-Item Env:PYTHONPATH -ErrorAction SilentlyContinue
```

Deduplicate PDF paths on Windows: globbing both `*.pdf` and `*.PDF` returned each file twice because the filesystem is case-insensitive.

Browser PDF.js also successfully parsed the public primer and computed its SHA-256. The integrated browser blocks `file:///` paths outside trusted workspace folders.

### External archive indexing

Workspace file-search tools may not see `<MSTS_DOCS_ROOT>` when it is outside the open workspace; use read-only PowerShell enumeration after resolving the placeholder. Record exact filename, size, timestamp, hash, document metadata, first-page identity, and page count. Do not modify or convert originals in place, and do not copy the resolved root path into tracked output.

## Validation and known issue

Use `../scripts/validate-wiki.ps1` from this skill or invoke it from the wiki root as shown in `SKILL.md`.

After the initial `.ref`/`.mkr` pages were added, focused wiki validation passed for 31 files and 348 internal wiki links using a process-scoped PowerShell execution-policy bypass. Run the validator again after integration edits, followed by editor diagnostics and `git diff --check`.

## Recommended next work

Latest route-support batch (25 October 2026): added `MSTS-Hazard-Configuration.md` and `MSTS-Pickup-Configuration.md`. Both dedicated Word notes were successfully read with macros disabled and closed in `finally`; identities and section-level evidence are in the source register. Hazard `FileName` on a world object points to the definition, whose own `FileName` points to the animated shape. Corrected the world page's earlier direct-shape claim; TSRE5's direct loader is recorded as conflicting implementation behavior. The hazard note explicitly gives escape speed in m/s and start/end animation-key pairs, but not the `Distance` unit. Pickup material confirms `BASE`/`ARM` authoring conventions, not capacity units or animation-control semantics. No separate pickup catalog is established.

Gantry follow-up (25 October 2026): added `MSTS-Gantry-Configuration.md` from Yuri Sos's public Steam4me auto-placement tutorial plus three read-only catalog observations. Captured counted nested grammar, style 1/2, longitudinal separation versus span width, increasing-width ordering, shape origins, and independent world placements. Catalogs have UTF-16LE BOMs and lowercase-g `JINX0g0t` signatures. Hashes and corpus labels are on the page; no private paths or content files were added. `Sig_Test` contains two filename/distance pairs inside one entry: preserved as an observed variant, not proof of acceptance. FTS's checker uses `NotUsedLoader`, so it cannot validate the catalog. No dedicated gantry note was found in the archive inventory, nor a catalog parser in the examined FTS/TSRE5 surface. Route `.trk` `GantrySet` linkage remains unresolved.

Signaling configuration increment (25 October 2026): recovered the configuration-format section of `How_to_make_Signal_config_and_Script_files.doc` read-only with macros disabled (hash in source register). Expanded the existing signaling page rather than creating another overview. Established UV top-left/bottom-right order, ARGB with opaque alpha 255, zero-based head-local lamp/draw-state IDs, `SemaphorePos` as a floating-point key position, explicit MPH/KPH aspect units, and count-free `ScriptFiles` declarations. Important collection distinction: the note describes `SignalLights`/`SignalDrawStates` headers as max sequence ID + 1, not necessarily actual record count. TSRE5 corroborates partial display grammar but skips several bodies and fails to retain its local integer semaphore position; no full conformance claim. Added missing signaling sidebar/status entries. Source-to-script file declaration is separate from type-to-`SCRIPT` name association.

Signal-script increment (25 October 2026): expanded the same signaling page with marker/REM boundaries, historical ASCII contract, declarations, operator families, typed constants, external I/O, query signatures, and distinct missing-match results. Primary-era note lists a richer general language than examined FTS models: preserve loops/rounded/decimal forms and report unsupported behavior rather than rewriting. Function families `lr`/`mr` mean least/most restrictive; `this_sig_*` missing match is documented -1, next/opposing queries STOP. Hoevet internal title pages correct prior metadata-based attribution: Part 1 revision 5 and Part 2 revision 4, both 1 August 2009. Hashes and page map are in the source register; PDFs have redistribution restrictions and are not copied into the wiki. PDF font extraction had imperfect glyphs; operator spelling was cross-checked with Word note.

Activity event increment (25 October 2026): expanded `.act` with condition-versus-outcome distinction, count-free category blocks, five-value horizontal `Location` (last value radius), derived elapsed-seconds `Time`, action marker inventory, flat ordered `Wagon_List`, historical `Reversable_Event`, outcome-ID links, and activation processing. FTS groups effects by kind and does not preserve every duplicate/scalar outcome; TSRE5 has an ordered vector and additional pickup/speed-ignore tokens not modeled in FTS. Open Rails manual documents service/start-time-qualified AI location triggers and extension ID-first matching; not original MSTS behavior. Added activity location to shared coordinate catalog. No primary-era runtime claims or new corpus experiments.

Service/traffic schedule increment (25 October 2026): corrected conflated initial outlines. `.srv` has nested count-free `TimeTable/StationStop` templates, not instance start/arrival/departure times; TSRE5 retains ending speed/world selectors/stops that the narrow FTS reader does not model. `.act` AI instances carry positional service/start, UID, and flat efficiency/skip/distance/platform fields; `.trf` instances instead carry arrival/departure/skip/distance/platform. FTS joins the first case-insensitive service-stem + start match, not UID or display `Name`. Embedded player schedule has positional start but no service name; TSRE5/content also retain player metadata outside it, omitted by the FTS model. Flat groups commit on platform in FTS and can carry previous values; TSRE5 has parallel vectors. External negative-time correction differs from player loading. Open Rails manual documents percentage/100 efficiency and explicitly different AI departure behavior. Three read-only SCE companions corroborate signatures/UTF-16LE, distinct starts for one service, sparse template indices, and pre-start player arrival; hashes/provenance limits in source register. No assets republished, no original-runtime claims.

Activity placement/override increment (25 October 2026): expanded the four remaining activity families on the existing `.act` page. Count-free `ActivityObjects` embeds `Train_Config/TrainCfg`, unlike the external `.srv` reference. Corrected tightly coupled consist-page outline: positional configuration ID, child `UiD`, empty `Flip`, vehicle-basename then folder, and explicit ORTS extensions. `Tile`, zone `StartPosition` and `EndPosition` are horizontal four-value tuples; actual readers accept float local components despite older four-integer grammar comments. FTS builds temporary posts from route `TempRestrictedSpeed`, not per-zone speed fields. Direction unresolved: FTS model comment conflicts with runtime zero/remainder mapping; TSRE5 normalizes positive values, sample has 131. FTS reverses source vehicle order/flips for runtime placement and applies half-car adjustment; not an original convention claim. Failed-signal integer references resolve TDB items in TSRE5, but no FTS effect consumer or local corpus example found. Passenger records override TDB counts by either endpoint in FTS, later matching entry wins with unresolved warnings. Same hashed SCE activity supplies loose consists, two zones, three passenger records. Public manual supplies operational context, no primary-era spec or original-runtime test. Added coordinate catalog rows and durable sidebar anchors.

Vehicle physical-schema increment (25 October 2026): recovered v2 Word guide read-only/macros disabled, same registered hash; entry-level citations for introduction/Type/WagonShape/Size/Mass/CentreOfGravity/InertiaTensor/Sound/CabView. Corrected `.eng` outline: sibling top-level Wagon and Engine, positional IDs, Engine/Wagon reference, child engine Type rather than category root. Guide explicitly gives Size width/height/length metres excluding couplings and CoG local metre offsets; Mass prescription is suffixed metric tonnes, not proof of original bare-mass acceptance. FTS bare mass is kg, t is 1000kg; FTS clamps low mass and warns/resets CoG Z beyond +/-1m, not original source constraints. InertiaTensor/Box carries dimensions, not nine inertia components; guide recommends matching Size but inspected engine differs, carriage matches. FTS/TSRE5 examined readers do not model inertia, so preserve it. Distinguished metadata EngineFile from physical MSTSWagon parser, real WagonShape/CabView/Inside PassengerCabinFile tokens from property names. Two hashed read-only 30000 samples confirm UTF-16LE JINX0D0t and sibling structure; producer provenance unverified. Public OR physics Wind Resistance confirms derived Size use. No primary publisher attribution or original-runtime experiment.

Coupling/brake foundations increment (25 October 2026): recovered same v2 guide read-only/macros disabled, entries Coupling/Buffers/BrakeEquipmentType/BrakeSystemType/MaxBrakeForce/MaxHandbrakeForce. Corrected invented Tension/Compression nested legacy outline: Spring has stage pairs Stiffness/Damping/Break/r0, two extension-dependent stages not tension/compression or front/rear. Guide documents CouplingUniqueType and CouplingHasRigidConnection (historical, not ORTS-only); guide says Buffers unused, samples still serialize separate blocks. Stiffness/damping guide wording dimensionally ambiguous; observed N/m and N/m/s, FTS legacy stiffness N/m but no explicit legacy damping/type/unique-type or buffer handlers in examined wagon parser. Advanced ORTS stiffness uses Force readers, so not a drop-in conversion. FTS simple r0 derives/clamps slack, zero second break becomes 2e7N; source values retained. TSRE5 only corroborates coupling list/type/velocity/r0 and brake system, not full spring semantics. Brake system scalar distinct from comma-separated equipment, preserve auxilary_reservoir. Guide vocabulary conflicts (vacuum/vacuum_brake, ep_brakes/ep_brake); FTS switch skips some historical options and lacks manual's Distributing_Valve case. ECP/EP and vacuum twin/single map to same classes in examined factory; factory fallback is derived behavior. Guide force entries' Engine column conflicts with common-wagon parser/content placement. Hashed carriage repeats equivalent 40kN/40000N records. No original-runtime experiments, new assets, or publisher attribution.

Pneumatic/controller increment (25 October 2026): expanded existing vehicle page with cylinder-pressure, release/application/charging rates, emergency volume/multiplier, triple-valve ratio, and powered-controller ownership/notch shape. Same v2 guide recovered read-only/macros disabled with entry references; Engine labels conflict with actual common-Wagon reader/sample placement. FTS air defaults PSI/PSI/s, vacuum counterparts inHg/inHg/s, controller fields PSI/PSI/s; internal PSI names do not identify source units. BrakePipeVolume explicitly OR-specific despite no prefix. FTS fallback wagon dispatch depends on active system/order; volume normalization cubic feet to m3, ratios not volumes. Guide ratio numerator unclear, FTS models aux/cylinder. Public OR Native Braking defaults/release charging discussion remains derived, not deletion guidance. VarControl min/max/step/initial + counted Notch(position,smooth,function) established, full function enum deferred. Same hashed 30000 files provide air/EP examples, no vacuum corpus claim or independent solver/original runtime test.

Diesel increment (25 October 2026): same v2 guide recovered read-only/macros disabled; added Engine/Type Diesel core power/force/velocity, RPM and change-rate, fuel volume/hour endpoints, historical DieselEngineType and flat GearBox records. FTS defaults W/N/m/s versus guide quantity descriptions kW/kN/MPH; gearbox speed arrays specifically MPH-default with current gear-count length, force arrays marked legacy. RPM numeric None category, not suffix acceptance. GovernorRPM is ORTSDieselEngineGovernorRPM extension; ORTSDieselEngineMaxPower shaft versus legacy MaxPower rail per public manual. Fuel bare litres, gal US, g-uk imperial in FTS versus guide unspecified gallons; hourly fields read Volume then runtime /3600, not arbitrary /h suffix support. Historical DieselEngineType no handler found in examined FTS search, separate ORTSDieselTransmissionType. TSRE5 independently corroborates only scalar power/force/speed/type. One hashed read-only U20FdC52 diesel sample, UTF-16LE/JINX0D0t, explicit gal/MPH/kW/kN and plain RPM, provenance unverified; no gearbox corpus/original-runtime claim. Public OR manual synthesized engine/curves remain extension behavior.

Electric increment (25 October 2026): same guide extracted read-only/macros disabled and closed; entries Type/MaxCurrent/Engine controllers/TwoState/Pantograph and brake-cut interlocks compared with same hashed 30000 electric sample, public OR physics, independent TSRE5 scalar reader, and FTS. Added shared performance reuse, amperes category, force-scaled ammeter/current-display caveat, route MaxLineVoltage (legacy reader None, runtime volts) versus invented per-engine voltage/frequency fields. Sample max continuous force exceeds MaxForce with estimate comments, preserved as calibration conflict. Guide PantographToggle1 TwoState on/off/default tuple, sample 0 1 0; no explicit handler in examined FTS EngineControllers parser. ORTSPantographs is Wagon-level, count-free repeated Pantograph/Delay time blocks, separate from controller/cab/animation; parser rejects empty block and runtime initializes at least two, not legacy shape count. Circuit-breaker, script supply and main/aux delays are extensions; default FTS supply filters route voltage and gates on panto/breaker/timers, not original contact model. Historical DoesBrakeCutPower and cylinder threshold distinguished from ORTS pipe-pressure extensions. No original-runtime experiment; current limiting, voltage compatibility, original state/numbering remain open.

Steam core increment (25 October 2026): same guide recovered read-only/macros disabled and closed; boiler/fire/water/tender mass, cylinder geometry, regulator shaping and controller entries compared with hashed 310/310.eng, public OR physics and FTS; TSRE5 only category evidence. Cylinder guide inches versus FTS distance metre-default; boiler ft³-default and pressure PSI-default, tender/shovel guide lb versus FTS kg-default. Legacy MaxBoilerOutput lb/h and CoalBurnage lb/hp/h retained; no explicit handlers in examined FTS parser for these, BoilerEffectivity, MaxFireMass/IdealFireMass/MaxWaterMass, CylinderVolume/Effectivity, regulator-shaping group. Derived fire/output properties are not source records. MaxWaterMass guide gauge-glass usable mass, not total/tender volume, no explicit guide unit; sample lb. Regulator/Cutoff separate EngineControllers VarControl tuples, sample signed cutoff and NumNotches 0; FTS generic notch reader reads but does not enforce count. Guide CutoffSmallestSetting equates cutoff/regulator in prose, conflicting with own separate inventory. Preserve Openning spellings. Sample UTF-16LE/JINX0D0t, explicit in/lb/psi/ft³/rates, quoted annotated fire mass, unverified provenance/no execution claim. Modern ORTS grate/evaporation/boiler-efficiency/cylinder and tender-wagon overrides kept separate. No original-runtime experiment/independent steam solver.

Steam auxiliaries increment (25 October 2026): guide entries for injector sizes/types/three-value limits; exhaust, safety-valve usage, priming factor/level, blast exponent, cylinder-cock power efficiency; and small/large vacuum-ejector rate/power/boiler-threshold fields compared with `310/310.eng`, public OR manual and FTS. Sample uses mm injectors, 0/1 live/exhaust types, mixed PSI+0..1 limit tuples, lb/h exhaust/safety/ejectors, and unitless tuning; source provenance unverified. FTS explicit engine handlers among these legacy entries are the small/large ejector lb/h fields (mass-rate default converted lb/s). No handlers located for listed injector sizes/types/limits, exhaust/safety consumption, priming/blast, or cylinder-cock efficiency; controller fields are distinct from component definitions. OR manual's modern injector size/type extensions and 70–90% water operating model are not legacy defaults. No original-runtime experiment or independent steam solver.

CVF increment (25 October 2026): added initial `.cvf` root/view/control-family schema, byte identity for read-only 380 sample (UTF-16LE/JINX0h0t, 14,226 bytes, SHA-256 in register) and two local authoring notes extracted read-only/macros disabled. Community BNF labels h/version 0, describes three interleaved views and 11 control families; sample has three view groups and counted 25 controls. Added compact BNF field sequences for dial, gauge, digital, framed controls, signal, multistate, firebox, and digital clock; documented count/list, color, and state shapes, flagging BNF/FTS differences (`ScalePos`/`Pivot` integer vs float and generic `Position` vs observed control rectangles) and unsupported semantics. FTS accepts reordered and inconsistent discrete frame maps with repairs; treat as derived tolerance only. Open Rails 1.5.1 Cabs manual confirms `ScreenDisplay`/ETCS as OR enhancements, not legacy grammar. Root Position/Direction vectors' source units unresolved; control rectangles are pixel ints. BNF includes optional fourth root Position value and two-string Type. Cab bitmap note says even frames except needles/top-left order; not full CVF spec.

CVF corpus and cab-boundary increment (25 October 2026): compared public TGV Atlantique pack files at a pinned GitHub commit: two related versions declare 149 and 152 controls, both with three view groups and `EngineData`; the 152 variant includes leading `MultiState` controls. Same pack also has repeated byte-identical common/vehicle copies, so count them once. A separate VSC parser-support fixture has one view group, five controls, distinct `CabViewFile`/`CabViewWindowFile` resources and relative common-cab references; it is a fixture, not MSTS runtime evidence. Updated schema notes only these observations; no universal slot/count assertion.

Separated `.eng` 2D `CabView`, `.wag` `Inside` passenger-interior shape/head-position records, and Open Rails `Wagon/ORTS3DCab` shape/camera/CVF path. OR manual describes `CABVIEW3D` shape+texture+CVF association, same-stem preference and 2D-CVF fallback, shape-part instrument matching/order. FTS reader separately resolves `_rv.cvf` and CABVIEW3D shape/CVF fallback paths; those are implementation behavior. Passenger-view and 3D cab records are distinct; no original MSTS 3D-driver-cab grammar claim. No assets were republished and no MSTS runtime/editor tests performed.

Brake/controller increment (25 October 2026): expanded engine-side air-reservoir/compressor and pipe/leak fields from the recovered v2 guide; noted the `AirBrakesAirCompressorPowerRating` field-name vs ft³/s prose conflict and retained guide-provenance uncertainty. FTS parses engine main-reservoir volume/pressure, restart threshold, compressor rate/mode, main-reservoir-pipe limit and train-pipe leak; its runtime gates compressor on/off by auxiliary power and pressure thresholds, scales mechanical diesel/control charging by RPM, and propagates pressure between connected adjacent cars by pipe volume. These are derived model behaviors, not original MSTS proof. `VacuumBrakesVacuumPumpResistance` is force; vacuum pump/ejector interaction remains open.

Added community Open Rails valve-profile examples and compared G-6 `OverchargeStart` labeled “Release” against A-6 `ReleaseStart` / `RunningStart`; profile and `ORTSLabel` matter, so no universal function equivalence. FTS `MSTSNotch` strips optional controller prefixes, recognizes finite function suffixes and logs unknown types before mapping to dummy runtime state. Its notch parser consumes the declared count but reads actual ordered `Notch` children; no MSTS count acceptance claim. Complete original token inventory and semantics remain open. No original MSTS runtime tests.

Operations edge-case increment (25 October 2026): reviewed activity direction/anchor disagreement, speed-zone endpoints, failed-signal references, passenger overrides, and the distinction between `.srv` stop templates and flat `.act`/`.trf` schedules. Added a scoped community report: an Elvas Tower user reports that Open Rails 3190 displayed an AI train scheduled at 00:08 after changing its activity start from 480 to 86880; the advice explicitly says MSTS acceptance was not tested. FTS normalizes negative parsed integer external arrival/departure values using service-start and companion-time values, while player schedules use a different constructor path. The reader converts time values to integers first, so negative fractional lexical values need not take that branch. Neither observation resolves original MSTS rollover or negative-sentinel semantics. No original MSTS/editor experiment was performed.

Signaling/runtime conformance increment (25 October 2026): compared the historical signal-script language/function contracts with the FTS legacy interpreter and update path. FTS stores declared `float` and local values as integers; decimal literal constants do not use its `int.TryParse` constant path; rounded comparisons map to the same condition enums as ordinary comparisons; its arithmetic operator set is integer `+ - * / %`, with division by zero setting the intermediate to zero. `next_sig_lr/mr` fall back to STOP; `this_sig_lr/mr` maps Unknown to -1, except the underlying `this_sig_lr(NORMAL)` aggregation returns CLEAR_2 when no such head exists. `dist_multi_sig_mr` uses a route-aware search. Script-file associations are case-insensitive and duplicate mappings warn while retaining the first association. Full updates iterate signal list order; partial updates process a rolling slice, so do not infer a stable universal same-position order. These are derived FTS behaviors only; Open Rails shares ancestry, no focused automated query/numeric conformance suite was located, and no original MSTS execution occurred.

Route/world corpus increment (25 October 2026): inspected local SCE and FCP2022 route copies read-only; provenance is unverified. SCE sample: 114 world tiles; all inspected collision records carried `CollideFlags`; 13/300 forests omitted `TreeTexture` while retaining the other surveyed fields; all 29 transfers had `FileName`, `Width`, and `Height`. FCP2022 folder sample: 1,829 world tiles and 62,147 textured forests; companion database files use the FCP2021 basename. An initial SCE TDB/world scan parsed 4,514 vector-section records and reported 416 no-`TrackObj` lookups (233 tile/UID keys) plus 63 explicit/location tile differences. A later field-offset verification found the prior aggregate shape comparison used the wrong column; those route-wide counts have not been rerun with complete packed-world decoding and are provisional, not validity or original-MSTS findings. One readable SCE text tile independently resolved all 109 relevant TDB section records to `TrackObj` with matching shape IDs. One SCE world tile reuses UID 413 across `TrackObj` and `Static`; preserve the type and report the collision, do not auto-renumber. Community forest guidance and a 2016 `CollideFlags` discussion are registered as scoped evidence, not format specifications. Sample hashes, counts, and caveats are in `MSTS-Research-Sources.md`; world/identity guidance and status pages were updated. No assets were copied and no commit was made.

Route-network authoring increment (25 October 2026): recovered two local level-crossing Route Editor notes read-only with Word macros disabled. `How to Place and modify a level crossing.doc` describes road/track-overlap placement, one marker per track lane, road-traffic stopping, opposite-side crossings, and invisible-but-functional crossings. `How to Create a Level Crossing.doc` describes animated gate pivots, `GATE1` through `GATE4`, and in-game versus editor animation. Both have unverified publisher/distribution provenance and are registered with byte sizes and hashes; neither specifies serialized crossing parameters or numeric semantics. The notes' use of "lane" is not assumed to match TSRE5's detected rail-road intersection pairing.

Compared the crossing, crossover, pickup, and sound-region schemas with TSRE5 at commit `af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf`. The editor creates one rail and road item per detected crossing intersection, groups world links by database, and initializes some crossing values (30/20 parameters, zero probability/first flag value, 60/60/4 timing); these are not original MSTS defaults. Its crossover placement looks for exactly two track candidates within 0.2 route-coordinate units of each transformed `XoverPts` point; this is not an MSTS tolerance. Its sound-region expansion scans a rotated 30-unit half-span and skips sub-0.5-unit and same-node candidates; also editor-specific. Pickup handling retains the two-value serialized records and treats second `PickupType` value 1 as infinite, while the local primary-era pickup note establishes only `BASE`/`ARM` animated shape conventions, not capacity units/flags. The source register and world, TDB, pickup, and sound docs record evidence boundaries. No MSTS runtime or Route Editor experiment was performed.

Car-spawner, TDB/world, and route-section increment (25 October 2026): read `How to Make a Car Spawner .doc` with Word macros disabled and recorded its identity in the source register. The note describes the two-endpoint road-lane marker, traffic flow opposite the strobing line, bends but not corners, frequency/speed property editing, level-crossing use, and a count-led shape list; it recommends duplicate entries to weight appearance but says nothing about the second numeric field present in observed catalogs. Three local catalogs (tutorial route 3, SCE 20 with eight repeated names, FCP2022 16) match their declared counts and all serialize a second numeric token. Hashes and provenance caveats are in the source register; values are not claimed to be metres.

Read-only route `tsection.dat` inventory: SCE header/actual records were `TrackSections 882/569` and `SectionIdx 241/232 TrackPath`; FCP2022 `1088/548` and `535/534`. IDs are unique in those sampled collections. Two small test-route files carry declared collection values with no record children; no MSTS acceptance claim. File hashes are recorded.

TDB/world audit correction (25 October 2026): TSRE5's indexed vector-section writer confirms the flat record order starts with geometry section ID (`param[0]`), shape ID (`param[1]`), world tile X/Z (`param[2:4]`), then world UID (`param[4]`); `param[5:7]` are flags/reserved values. The earlier aggregate shape comparison used the wrong offset and is withdrawn. A recheck of the readable SCE text tile `w-006111+015146.w` confirms all 109 relevant TDB vector records resolve to TrackObj and their shape IDs match. Whole-route counts (416 no-TrackObj hits and 63 differing location-tile values) were not rerun with complete decoding of packed world files and correct field offsets; retain only as provisional leads. World/source docs and status were corrected, and the source register records this limit. Do not use the old aggregate as an established mismatch/tolerance finding.

tsection collection-header increment (25 October 2026): compared two local route samples with TSRE5 at pinned commit `af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf`. Its route writer derives leading values from global/route index-limit differences and emits only non-null slots, demonstrating an implementation-specific reason headers may exceed child counts when IDs are sparse. Its reader stores parsed sections/shapes by explicit ID, replacing an existing slot on duplicate IDs. These observations do not identify the producers of SCE/FCP2022 or establish original MSTS/Route Editor rules. Added a qualified note to the track-section page and updated the roadmap; original editor experiments and broader route corpus checks remain open.

Dynamic-track migration increment (25 October 2026): compared the standardized global `tsection.dat` project's public README with TSRE5's route index-repair path at commit `af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf`. The README warns that editing dynamic track before updating a route can corrupt other dynamic sections and describes a tool-led ID update followed by operations on uncompressed world files and generated database rebuilds. TSRE5 illustrates the reference scope: separate section/shape maps are applied to route-local section/path definitions, world `TrackObj` and `Dyntrack` references, and TDB vector/junction references. These are community/implementation evidence, not original MSTS conversion requirements. Added cross-file migration guidance to the world and track-section pages, registered the pinned implementation scope, and updated the roadmap. No original Route Editor experiment or route migration was run.

Route `tsection.dat` corpus comparison (25 October 2026): scanned 90 local route-root candidate files read-only; exact-byte deduplication left 84 unique files. The inventory parsed 120,228 `TrackSection` records and 51,705 `TrackPath` records, with no repeated explicit IDs within a file; six unique files had neither record type. `TrackSections` header values equalled child counts in 1/84 files, and `SectionIdx` in 31/84; remaining headers were larger. Three UTF-16 TDB samples were parsed at the fixed 16-value vector-section width: SCE had 417 rows whose shape value matched 229/232 route path IDs; the FCP2022-folder `FCP2021.tdb` had 452 rows matching 403/534 IDs; PRR_EAST_REG-2 had 2,222 rows matching 1,034/1,172 IDs. The world files had not been decoded at the time of this TDB comparison; the later PRR binary-world scan is recorded below.

One PRR_EAST_REG-2 route `tsection.dat` sample (500,346 bytes; SHA-256 `99661964a5fa66d6fc5ad2eb3b5b45eb648fbfa3d51ac3d865cceb1d12a4651a`) contains nine `TrackPath` section references missing from its explicit route section table: `TrackPath` 41175→44686, 41254→44952/44954/44956, and 41255→44958/44960/44962/44964/44966. The adjacent global Build 00041 file has no such IDs; the route's Open Rails overlay has no `TrackSection` children. Keep this as an unresolved sample observation, not a validity finding; provenance is unauthenticated and no original MSTS test occurred. Route/TDB/global/overlay hashes and the comparison details are registered in `MSTS-Research-Sources.md`; `MSTS-Track-Sections.md` and `Documentation-Status.md` were updated.

Updated the car-spawner, world, TDB, track-section, source-register, status, roadmap, and continuation pages. Latest wiki validation passed: 34 files and 456 internal links; `git diff --check` passed. No MSTS/Route Editor experiment or asset redistribution occurred.

Packed PRR world-file increment (25 October 2026): confirmed the binary block framing against the FTS/Open Rails-derived SBR reader and token offset, including `World.cs`'s special handling of binary-world token value 306 as `Dyntrack`. A bounded read-only scan inflated all 1,651 local PRR `.w` tiles and parsed each root to its boundary, covering 484,004 top-level records and 1,038 `Dyntrack` records. Each dynamic-track object had one direct `SectionIdx`; the values span 1,036 distinct paths. Paths 41175, 41254, and 41255 were absent from all these fields and from the sampled PRR TDB vector-section shape values. The decoder did not parse every inline geometry slot, and the route corpus provenance remains unverified. Updated the track-section, world-file, research-source, roadmap, and continuation pages; no MSTS or Route Editor experiment was performed.

Archive provenance increment (25 October 2026): inspected the Internet Archive metadata and ZIP directory for `prr-east-v2-install`. The 1.394 GB ZIP contains a large ClickTeam installer executable rather than independently addressable route files. Its embedded public readme and the local route readme are both available, but not byte-identical; both repeat an ambiguous PRRFix06/PRRFix07 lineage claim. Registered the package and both readme identities, and narrowed the next step to finding a better-provenanced route copy or revision. The installer was not downloaded or executed.

PRR alternative-source search (25 October 2026): searched public repositories and route forums for a separate PRR route copy or component-level mirror. Results led back to the same large installer and community discussion; no independently comparable route databases or world tiles were found. Keep the nine path-to-section references unresolved and do not claim that the local files match the archived package.

World-sound increment (25 October 2026): read-only parsed the 1,219 local PRR `.ws` files. All use a UTF-16LE BOM, `JINX0W0t` text signature, and `Tr_Worldsoundfile` root; the set contains 17,559 `Soundsource` and 5,651 `Soundregion` records. Each source has `Position`, `FileName`, and `UiD`; regions carry sound-specific fields, repeated `TrItemId` pairs, and common world-object fields. The 15,408 observed `TrItemId` pairs all use selector 0; 1,004 regions have one link and the rest have two to seventeen. A representative region tile is registered by hash. Compared FTS/Open Rails' narrower sound-domain models with TSRE5's independent world-object editor behavior; neither is original MSTS evidence. No usable primary-era `.ws` semantics were found in the web search. Updated sound, world, source-register, roadmap, status, and continuation pages; no route assets were redistributed.

Next documentation batch: continue from the route-support backlog with car-spawner second-value semantics/units, defaults, optional base-list records, and malformed endpoint behavior; use primary/community documents and independent content where available, and keep original MSTS behavior separate from FTS/Open Rails and TSRE5. The PRR missing definitions and `.ws` coordinate/selector semantics remain open. Other follow-up includes level-crossing numeric semantics, malformed crossover acceptance, pickup units/flags, sound-region tuple meanings, original placement tolerances, steam plumbing, activity direction/anchor conventions, failed-signal effects, override ranges, schedule rollover/sentinels, sparse-collection behavior, lookup precedence, inertia defaults, spring/buffer runtime semantics, and original signal-script conformance. Corpus checks and runtime experiments remain optional support, not prerequisites for publishing qualified findings.

1. Confirm car-spawner units, defaults, optional base-list records, and malformed endpoint behavior against original content or controlled MSTS/Route Editor experiments.
2. Test unknown vector-section fields, TDB/world tolerances, and Route Editor repair behavior against a route corpus.
3. Test `tsection.dat` collection headers, duplicate IDs, uncertain shape fields, and dynamic-track conversion against original content and a controlled MSTS/Route Editor installation.
4. Complete route (`.trk`) field coverage and test `RouteStart`, units, missing databases, and alternate `FileName` values; complete path (`.pat`) flag, matching-tolerance, and malformed-graph coverage; then test `.act`, `.srv`, and `.trf` time units, references, event semantics, and malformed-record behavior.
5. In parallel, establish provenance and public preservation copies for the 2001 Word collection.

For every new topic, update the roadmap and source register rather than leaving discoveries only in chat history.
