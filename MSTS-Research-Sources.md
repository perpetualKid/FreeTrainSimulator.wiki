# MSTS research sources

This page records evidence used to reconstruct Microsoft Train Simulator (MSTS) domain knowledge. It distinguishes a document held in the research archive from a publicly accessible copy and from conclusions drawn by later implementations.

**On this page**

- **Register:** [Source-record fields](#source-record-fields) · [Verified sources](#verified-sources)
- **Archive and backlog:** [Local collection overview](#local-collection-overview) · [Research backlog](#research-backlog)

## Source-record fields

For each source, record:

- title, author or publisher, version, and date as stated by the document;
- evidence class from [[MSTS content|MSTS-Content]];
- topics and claims for which the source is relevant;
- a stable public or preservation URL, when one has been verified;
- filename, byte size, and SHA-256 for a locally preserved file when no public copy is known;
- page or section references for claims used in technical articles;
- unresolved provenance, authorship, or edition questions.

A local filename is an archive identifier, not a public citation. Public wiki pages should link to an accessible copy where possible. A hash can establish that two copies are identical, but does not establish authorship or accuracy.

## Verified sources

| Source | Evidence class | Coverage | Preservation status |
| --- | --- | --- | --- |
| Stephen Dearne (SDTrains), *A TDB Primer*, v1.2, 2009-2011 | Community documentation and experiments | TDB/world-file relationships, graph examples, track items, `tsection.dat`, and Route Editor repair/rebuild behavior | The local `TDB Primer v1.2.pdf` and the [UKTrainSim archive copy](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf) are byte-identical: 2,135,410 bytes, SHA-256 `2BC917256EC4B5ED4B92B266633E501643BDFE615222BE3FE08F2D474CD8FEF7`. The PDF has 45 pages; its embedded creation date is 28 January 2012. |
| Standardized global `tsection.dat` project, original community notes preserved in the current repository | Community-maintained data and documentation | Global index compatibility, allocated ID blocks, build handling, reuse policy, migration warnings, and dynamic-track conversion context | The [repository](https://github.com/perpetualKid/tsection.dat) contains `README.md`, the maintained `tsection.dat` artifact, and `LICENSE`; its README is the project's limited public reference/documentation layer. The [release list](https://github.com/perpetualKid/tsection.dat/releases) publishes builds `00041` through `00060`; the latest listed release is [Build 00060](https://github.com/perpetualKid/tsection.dat/releases/tag/00060), released 1 June 2024 at commit [`7ed28ba`](https://github.com/perpetualKid/tsection.dat/commit/7ed28ba6c43768811d112f17895486b8f01cfa2b). The repository identifies the contents as CC0, but exact authorship, dates, and file ancestry for each historical build still need a release-by-release inventory. Treat its ID allocation and compatibility rules as community policy and evidence, not official MSTS/Kuju documentation. |
| Piotr Gadecki, [TSRE5](https://github.com/GokuMK/TSRE5) | Independent implementation | Global and route `tsection.dat`, dynamic track, TDB/RDB track items, world-object links, static/collision/gantry scenery, forest and transfer regions, signal/platform/siding/speedpost/level-crossing/pickup/hazard/sound-region/car-spawner authoring, crossover pairing and shape-point placement, traffic-list loading, and ID synchronization | Public source repository. `TSectionDAT.cpp`, `TSection.cpp`, `TrackShape.*`, `DynTrackObj.cpp`, `TRitem.cpp`, `WorldObj.cpp`, `StaticObj.cpp`, `ForestObj.cpp`, `TransferObj.cpp`, `SignalObj.cpp`, `PlatformObj.cpp`, `SpeedpostObj.cpp`, `SpeedPost.cpp`, `SpeedPostDAT.cpp`, `LevelCrObj.cpp`, `PickupObj.cpp`, `HazardObj.cpp`, `SoundRegionObj.cpp`, `CarSpawnerObj.cpp`, and `TDB.cpp` have been consulted. Version-specific behavior should be tied to a commit when used for a conformance claim. |
| Jim Ward, [Explaining MSTS' Route Folder Structure](https://trainsimulator.org/steam4me/tutorials/rt_fold.html), 22 April 2002 | Community documentation | Route directory roles; distinction among terrain, placed world objects, world sounds, TDB operation, and route dynamic track | Preserved Steam4me copy updated 19 April 2010. Its missing-world-file statements are useful community observations but lack a published test procedure. |
| Open Rails manual, [Route-specific TrackSections and TrackShapes](https://open-rails.readthedocs.io/en/latest/features-route.html#route-specific-tracksections-and-trackshapes) | Derived implementation documentation | Open Rails route-local overlay, include behavior, and add/replace examples | Mutable project documentation, accessed 23 August 2026. This describes an Open Rails extension and must not be presented as original MSTS behavior. |
| FTS/Open Rails path readers and TrackViewer path writer | Derived implementation documentation | `.pat` root structure, `TrackPDP` and `TrPathNode` records, branch links, path flags, and round-trip writing | FTS [`PathFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/PathFile.cs), models, and enums; Open Rails [`PathFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/PathFile.cs), [`AIPath.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Simulation/Simulation/AIs/AIPath.cs), and TrackViewer [`SavePatFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Contrib/TrackViewer/Editing/SavePatFile.cs). These repositories share parser ancestry; comments and flag labels are implementation evidence, not original MSTS specification. |
| Open Rails activity, service, and traffic format code with TSRE5 activity/editor structures | Derived and independent implementation evidence | `.act` orchestration, `.srv` consist/path/timetable relationships, `.trf` AI-service collections, event categories, and cross-file loading | Open Rails [`ActivityFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/ActivityFile.cs), [`ServiceFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/ServiceFile.cs), and [`TrafficFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/TrafficFile.cs); TSRE5 [`Activity.h`](https://github.com/GokuMK/TSRE5/blob/master/Activity.h), [`Activity.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Activity.cpp), [`ActivityEvent.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityEvent.h), and [`ActivityTimetable.h`](https://github.com/GokuMK/TSRE5/blob/master/ActivityTimetable.h). FTS/Open Rails share parser ancestry; TSRE5 corroborates broad organization, not every field or original MSTS behavior. |
| FTS/Open Rails consist, vehicle, and cab-view format code with TSRE5 rolling-stock editor structures | Derived and independent implementation evidence | `.con` formation records, `.eng`/`.wag` vehicle-family boundaries, `.cvf` cab-view references, folder/name resolution, and common load/appearance relationships | FTS [`ConsistFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ConsistFile.cs), [`EngineFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/EngineFile.cs), and [`CabViewFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/CabViewFile.cs); Open Rails format sources; TSRE5 vehicle and cab editor structures. The preserved `*.eng and .wag file reference guide` provides additional parameter terminology but does not establish a complete original specification. |
| FTS/Open Rails shape and descriptor parsers with TSRE5 shape tooling | Derived and independent implementation evidence | `.s` indexed geometry, materials, transformations, LOD hierarchy, animations, `.sd` metadata, bounds, alternative textures, and shape-consuming references | FTS [`ShapeFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ShapeFile.cs), [`ShapeDescriptorFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ShapeDescriptorFile.cs), [`Shape.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Shape.cs), and [`SharedShape.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Shapes/SharedShape.cs); Open Rails shape sources; TSRE5 shape viewer/editor. The preserved `How to write shape data files` note adds authoring evidence with unverified publisher provenance. |
| FTS/Open Rails ACE parser with TSRE5 texture handling | Derived and independent implementation evidence | ACE envelopes, header options, channel records, mipmaps, BGR/BGRA and DXT surface formats, and texture lookup consumers | FTS [`AceFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/AceFile.cs) and [`Enums.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Enums.cs); Open Rails [`AceFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/AceFile.cs); TSRE5 `AceLib.cpp`, `AceLib.h`, `TexLib.cpp`, and `TerrainClient.cpp`. FTS/Open Rails share parser ancestry; TSRE5 provides independent decoder evidence. |
| FTS/Open Rails terrain readers with TSRE5 terrain tooling | Derived and independent implementation evidence | `.t` structured-binary hierarchy, encoded tile basenames, sample metadata, `_y.raw` elevation, `_f.raw` flags, shaders, patches, and water heights | FTS [`TerrainFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainFile.cs), [`Terrain.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Terrain.cs), [`TerrainAltitudeFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainAltitudeFile.cs), [`TerrainFlagsFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainFlagsFile.cs), and [`TileHelper.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Common/Position/TileHelper.cs); TSRE5 [`TFile.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TFile.cpp), [`TFile.h`](https://github.com/GokuMK/TSRE5/blob/master/TFile.h), and [`Terrain.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Terrain.cpp). FTS/Open Rails share parser ancestry; TSRE5 independently corroborates the broad structure but leaves auxiliary buffers and several patch fields unresolved. |
| Original MSTS route environment and terrain collection | Observed content | Clear/rain/snow/editor `.env` variants; terrain `.t`, `_y.raw`, `_f.raw`, `_e.raw`, and `_n.raw` bundle variants | The examined set contains 28 environment files across seven original-route directories and more than 4,000 terrain descriptor/raw files. Counts document this research sample, not universal requirements. Private corpus paths are intentionally omitted. |
| FTS/Open Rails sound-management, world-sound, and WAV runtime code with TSRE5 sound-region tooling | Derived and independent implementation evidence | `.sms` scalability groups, streams, triggers, playback commands, `.wav` RIFF/PCM handling, cue-point behavior, `.ws` records, and TDB/world sound-region links | FTS [`SoundManagmentFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/SoundManagmentFile.cs), [`Sound.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Sound.cs), [`WorldSoundFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/WorldSoundFile.cs), [`SoundSource.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Sound/SoundSource.cs), and [`OpenAL.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/OpenAL.cs); Open Rails sound runtime; TSRE5 [`SoundRegionObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SoundRegionObj.cpp). FTS/Open Rails share parser ancestry; TSRE5 independently supports sound-region editing. |
| Joseph Hoevet, *A Guide to Programming Signals for Microsoft Train Simulator*, Parts 1 and 2, December 2006 | Community technical reference | Signal-script language reference and programming patterns | Preserved locally as two PDFs of 20 and 28 pages. Stable public copies and a page-level evidence map remain to be established before detailed claims are attributed to specific passages. |
| *How to Make Signal Config and Script Files* and *How to Make Signals*, undated Train Simulator authoring notes | Primary-era documentation; publisher not yet verified | Signal configuration, signal scripts, and signal-model authoring | Preserved locally as legacy Word documents. Publisher, distribution context, hashes, and stable public copies remain to be established. |
| *How to Convert Files to Binary Format*, undated Train Simulator authoring note | Primary-era documentation; publisher not yet verified | Text versus binary distribution files, Unicode source files, `txt2uni`, and `ffeditc` conversion of world and shape files | Preserved locally as `How to convert files to binary format.doc`, 25,088 bytes, SHA-256 `E48DEAE1E7AED982D41B8A5C01F6D45C31CD3140166CA6713FD07928F94BE667`. No stable public copy has yet been verified. |
| *Microsoft Train Simulator Mapbuilding Hints and Tips: Laying Track and Terrain*, undated | Primary-era documentation; publisher not yet verified | Route Editor workflows for track sections, switches, terrain, and object placement | Preserved locally as `Laying Track and Terrain.doc`, 138,752 bytes, SHA-256 `9AFF19AD615D0A34A447D8ADB0A5C0C726047BC4E9662A22C5FEB018FE347ADA`. No stable public copy has yet been verified. |
| *How to Create Terrain Textures*, undated Train Simulator authoring note | Primary-era documentation; publisher not yet verified | Square, tileable terrain textures; example image dimensions; rotation and flipping without visible joins | Preserved locally as `How to Create Terrain Textures.doc`, 1,186,304 bytes, SHA-256 `DF7AB41D50730B17C21D5F0C28B8C1AB6308911F0FDE864A04D1A205E43B005C`. No stable public copy has yet been verified. |
| *.eng and .wag file reference guide*, revision represented by the `v2` file | Primary-era documentation; publisher not yet verified | Ordered rolling-stock parameters, units, comments, lights, and differences between engines and wagons | Preserved locally as `Eng_and_wag_file_reference_guidev2.doc`, 389,632 bytes, SHA-256 `A5A575A0CD213CF0F2C5CB50E8F0AA7C032858120AAA5E5D809336F6ECA4FB2B`. No stable public copy has yet been verified. |
| *How to write shape data files*, undated Train Simulator authoring note | Primary-era documentation; publisher not yet verified | `.sd` location, `Shape` root block, detail levels, alternative textures, bounding boxes, and collision behavior | Preserved locally as `How to write shape data files.doc`, 634,880 bytes, SHA-256 `417EE5ED7D5D21A9E9E152552D7266D8D6284ED17E4D85A2EA1A9F831B61566D`. No stable public copy has yet been verified. |

### TDB Primer evidence map

The primer is community research, not an original Microsoft/Kuju specification. Its strongest value is the author's worked observation of Route Editor output and repair behavior.

| Pages | Evidence used |
| ---: | --- |
| 1-3 | Stephen Dearne/SDTrains authorship, v1.2 contents, and 2009-2011 copyright statement. |
| 2 | Scope; relationship between the TDB and world tiles; explicit statement that the TDB syntax rules were not published in MSTS documentation. |
| 4-8 | Minimal track example and side-by-side TDB/world-file records, including `TrackDB`, `TrackNodes`, node types, `UiD`, `TrVectorSections`, and `TrackObj`. |
| 21-25 | Junction, crossover, pin, and `TrItemTable` worked examples, including the two-member crossover and vector-node `TrItemRef` ownership. |
| 27-31 | Track-item discussion and `tsection.dat` relationships. |
| 36-45 | Signal-item repair and MSTS Route Editor TDB rebuild observations. |

The primer does not provide a complete schema for every track-item type. Claims outside its worked examples still need observed-content, implementation, or experimental support.

## Local collection overview

The current research collection contains 41 files: 29 Word documents, 11 PDFs, and one CHM file. It includes several evidence families.

### Train Simulator authoring notes

The 2001-dated Word documents cover:

- binary conversion and Unicode preparation;
- shape creation, shape data, textures, modelling, lights, cabs, and passenger views;
- `.eng` and `.wag` files;
- track and terrain placement, marker files, reference files, and car spawners;
- signals, signal configuration/scripts, speedposts, hazards, pickups, and level crossings;
- the activity unpackager.

Their dates and subject grouping are consistent with an Editors & Tools or content-creation documentation set, but that context alone does not prove Microsoft or Kuju publication. Publisher and distribution-medium evidence must be recovered before these are labeled definitively as official documentation.

### Later manuals and community research

PDF metadata and title-page text establish the following identities. Classification describes the source, not the quality of every claim it contains.

| Local file | Verified identity | Pages | Evidence class and likely use |
| --- | --- | ---: | --- |
| `AbacusTSMManual.pdf` | Abacus, *Train Sim Modeler Manual*; PDF created 30 November 2001 | 282 | Commercial tool manual; shape and rolling-stock authoring workflows. |
| `Activity-Editor-by-Dirk-Roscher.pdf` | *Activity Editor by Dirk Roscher*; PDF created 30 March 2021 | 8 | Community/tool-design document; proposed activity-editor views and workflows. |
| `Content-checker.pdf` | *ORTS File Checker*; PDF created 19 October 2021 | 7 | Open Rails tool documentation; content validation behavior. |
| `fahren-mit-dampfloks.pdf` | Ernst Triet, *Fahren mit Dampfloks der RhB von simtrain.ch*; PDF created 19 November 2009 | 5 | Community operating guide; not file-format evidence. |
| `OpenRails-Testing-Manual.pdf` | Open Rails Team, *Open Rails Manual*, release 1.3.1-beta, 29 November 2019 | 243 | Derived implementation documentation; compatibility and simulator behavior. |
| `orts_trackviewer_manual.pdf` | *ORTS TrackViewer: Viewing MSTS tracks and editing MSTS paths*; PDF created 9 April 2014 | 20 | Open Rails tool documentation; TDB visualization and path editing. |
| `routebuilding.PDF` | Michael Vone, *Step-by-Step Guide to Building Routes for Microsoft Train Simulator*; PDF created 29 October 2002 | 388 | Community/commercial route-building guide; Route Editor behavior and content relationships. |
| `signalling_operational.pdf` | Roeterdink, *Signalling - operational changes*, version P0.1; PDF created 31 January 2013 | 9 | Open Rails design documentation; not evidence of original MSTS behavior. |
| `TDB Primer v1.2.pdf` | Stephen Dearne/SDTrains, *A TDB Primer*, v1.2 | 45 | Community reverse engineering and experiments; detailed above. |
| `Understanding MSTS Signal Scripting Language Part 1 (1).pdf` | Joseph Hoevet, *A Guide to Programming Signals for Microsoft Train Simulator, Part 1: Language Reference*; PDF metadata dated 5 December 2006 | 20 | Community technical reference; signal-script language and structure. |
| `Understanding MSTS Signal Scripting Language Part 2.pdf` | Joseph Hoevet, *A Guide to Programming Signals for Microsoft Train Simulator, Part 2: Programming Guide*; PDF metadata dated 13 December 2006 | 28 | Community technical reference; signal-script programming patterns. |

Dates in this table are embedded PDF creation dates unless the document itself states otherwise. They are not automatically publication dates.

## Research backlog

- Recover publisher, package, and distribution metadata for the 2001 Train Simulator authoring documents.
- Find stable public or preservation copies of the 2001 Word documents and compare hashes or content.
- Catalog all 41 files with title-page metadata, language, page count, topic tags, and rights/preservation status.
- Locate a stable public copy and edition history for Michael Vone's route-building guide.
- Locate stable public copies and publication history for Joseph Hoevet's two signal-scripting guides.
- Record which documents contain original experiments and which restate implementation behavior.

See [[Kuju structured file format|MSTS-Kuju-Format]], [[track database (`.tdb`)|MSTS-Track-Database]], [[track section database (`tsection.dat`)|MSTS-Track-Sections]], and [[world files (`.w`)|MSTS-World-Files]] for technical claims derived from these sources.