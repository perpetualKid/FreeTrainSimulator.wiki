# Documentation Status

This page is the source of truth for wiki coverage. Use it to track which topics already have maintained documentation, which pages are only partial, and which high-value topics still need their first proper article.

## Status meanings

- **Published**: usable as the canonical page for that topic.
- **Partial**: valuable content exists, but coverage is incomplete or still shaped like a placeholder.
- **Planned**: the topic should exist in the wiki, but still needs its main article.

## Coverage overview

| Area | Topic | Status | Canonical page | Notes |
| --- | --- | --- | --- | --- |
| User docs | Profiles | Published | [[Profiles]] | Good feature-focused article. |
| User docs | Logging | Published | [[Logging]] | Covers purpose, location, and customization. |
| User docs | RailDriver | Published | [RailDriver](RailDriver-Support) | Short but usable. |
| User docs | Linux / Wine | Published | [Linux Wine](Linux-Wine) | Platform-specific setup notes. |
| Platform | .NET runtime | Published | [FreeTrainSimulator on .NET](.NET-Framework) | Current runtime guidance plus history. |
| Developer docs | Code development | Published | [Code Development](Code-Development) | Build prerequisites and tool restore. |
| Architecture | Content format / storage | Published | [Content Format](Content-Storage) | Good rationale and adoption notes. |
| MSTS knowledge | Content structure and roadmap | Published | [MSTS Content](MSTS-Content) | Entry point and target structure for preservation work. |
| MSTS knowledge | Kuju structured file format | Partial | [Kuju File Format](MSTS-Kuju-Format) | Text and binary foundations; SIMISA signature details remain incomplete. |
| MSTS knowledge | Track database (`.tdb`) | Partial | [Track Database (.tdb)](MSTS-Track-Database) | Graph, vector sections, rail item schemas, road level crossings, and RDB car-spawner endpoints documented; unknown fields and original-behavior confirmation remain. |
| MSTS knowledge | Track sections (`tsection.dat`) | Partial | [Track Sections](MSTS-Track-Sections) | Global and dynamic-track grammars documented; uncertain fields and producer-specific bounds need experiments. |
| MSTS knowledge | Route definition (`.trk`) | Partial | [Route Definition](MSTS-Route-Definition) | Root structure, route identity, start position, environment, defaults, and database naming are documented; original required fields, units, and editor behavior remain incomplete. |
| MSTS knowledge | Path files (`.pat`) | Partial | [Path Files](MSTS-Path-Files) | Track data points, linked main/siding nodes, TDB resolution, preservation rules, and flag uncertainties are documented; original field requirements and editor tolerances remain incomplete. |
| MSTS knowledge | Activity files (`.act`) | Partial | [Activity Files](MSTS-Activity-Files) | Activity header, player/AI service relationships, event groups, preservation rules, and Open Rails boundaries are documented; original required fields and event semantics remain incomplete. |
| MSTS knowledge | Service files (`.srv`) | Partial | [Service Files](MSTS-Service-Files) | Consist/path references and timetable structure are documented; original units, required records, and editor behavior remain incomplete. |
| MSTS knowledge | Traffic files (`.trf`) | Partial | [Traffic Files](MSTS-Traffic-Files) | Ordered AI-service structure and activity/path relationships are documented; original timing, UID, and platform-reference semantics remain incomplete. |
| MSTS knowledge | Consist files (`.con`) | Partial | [Consist Files](MSTS-Consist-Files) | Ordered vehicle entries, folder/name references, orientation, load data, and service relationships are documented; original UID, load, and metadata semantics remain incomplete. |
| MSTS knowledge | Vehicles and cab views (`.eng`, `.wag`, `.cvf`) | Partial | [Vehicles and Rolling Stock](MSTS-Vehicles-Rolling-Stock) | File-family boundaries, common physical records, brakes/couplers, engine and wagon groups, cab controls, cross-file references, and preservation rules are documented; detailed physics, defaults, and original cab grammars remain incomplete. |
| MSTS knowledge | Shape files (`.s`, `.sd`) | Partial | [Shape Files](MSTS-Shape-Files) | Shape geometry, LOD structure, optional descriptors, asset lookup, and preservation boundaries are documented; complete geometry, animation, texture-flag, and collision semantics remain incomplete. |
| MSTS knowledge | Texture files (`.ace`) | Partial | [Texture Files](MSTS-Texture-Files) | ACE container structure, surface formats, channels, mipmaps, compression, texture references, and preservation boundaries are documented; complete header, seasonal lookup, and original encoder semantics remain incomplete. |
| MSTS knowledge | Sound assets (`.sms`, `.wav`, `.ws`) | Partial | [Sound Assets](MSTS-Sound-Files) | Sound-management structure, WAV payloads, world-sound records, references, and preservation boundaries are documented; original trigger, codec, loop, and world-sound semantics remain incomplete. |
| MSTS knowledge | Signals and signal scripts | Partial | [Signals and Signal Scripting](MSTS-Signals-and-Scripting) | `sigcfg.dat`, script structure, lights, aspects, shapes, subobjects, world/TDB relationships, and preservation boundaries are documented; the complete script API, flags, lookup precedence, and original semantics remain incomplete. |
| MSTS knowledge | Terrain files (`.t`, `.raw`) | Partial | [Terrain Files](MSTS-Terrain-Files) | Tile bundles, encoded basenames, structured-binary metadata, sample grids, shaders, patches, water heights, elevation and flag buffers, observed variants, and preservation rules are documented; auxiliary buffers, patch fields, and most flags remain unresolved. |
| MSTS knowledge | Environment files (`.env`) | Partial | [Environment Files](MSTS-Environment-Files) | Route/activity selection, sky, satellites, lighting, water, fog, precipitation, wind, animated shaders, texture lookup, and original-route variants are documented; complete units, shader semantics, wind variants, and patch-map format remain unresolved. |
| MSTS knowledge | Experimental validation | Partial | [Validation Experiments](MSTS-Validation-Experiments) | Reproducible protocols and matrices are documented; the SCE corpus has an initial static characterization, while graph/cross-reference checks and controlled MSTS/Route Editor results remain open. |
| MSTS knowledge | World files (`.w`) | Partial | [World Files](MSTS-World-Files) | Tile/object identity, shape-backed scenery, forests, transfer regions, track-bearing records, and major interactive schemas documented; uncertain fields, original behavior, and `.ws` coverage remain. |
| Tooling | Toolbox | Partial | [[Toolbox]] | Page exists, but needs usage and workflow coverage. |
| Localization | Translations | Partial | [[Translations]] | Page exists, but needs contributor workflow and conventions. |
| News-linked feature | GameSave format | Planned | n/a | News item exists, but no dedicated deep-dive page yet. |
| News-linked feature | Multiplayer standalone server | Planned | n/a | Document startup modes, ports, and expected roles. |
| News-linked feature | Dispatcher View | Planned | n/a | Should explain view concepts, controls, and use cases. |

## Next documentation priorities

1. Add route-configuration and authoring-support documentation for `ttype.dat`, `speedpost.dat`, `carspawn.dat`, `.ref`, marker, hazard, and pickup files.
2. Deepen [terrain files](MSTS-Terrain-Files) and [environment files](MSTS-Environment-Files) with auxiliary-buffer formats, complete patch fields and flags, shader semantics, wind variants, units, and the water patch-map format.
3. Deepen [signals and signal scripting](MSTS-Signals-and-Scripting) with the complete script API, flags, lookup precedence, primary-era source map, and producer variants.
4. Complete route-definition `.trk` coverage from primary-era documentation and observed route variants, including field presence, units, ordering, and `RouteStart`.
5. Deepen activity, service, traffic, path, and consist pages with complete record inventories, event/timetable structures, units, defaults, and producer variants.
6. Deepen rolling-stock and cab-view coverage into a parameter reference organized by common records, propulsion type, brakes, couplers, lights, freight, sound, and controls.
7. Complete remaining shape, texture, sound, world-object, and asset-lookup schemas, preserving unresolved fields and implementation boundaries.
8. Catalog ancillary, editor-generated, backup, package, and producer-specific formats needed for preservation and lossless handling.
9. Expand [[Toolbox]] and [[Translations]] into canonical contributor workflow pages, then add dedicated GameSave, Multiplayer Server, and Dispatcher View articles.

Use corpus inspection or controlled runtime experiments only where they materially strengthen a documented claim. They are supporting evidence, not gates for documenting known structures, observed variants, conflicts, and open questions.
