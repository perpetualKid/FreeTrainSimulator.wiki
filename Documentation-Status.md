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
| MSTS knowledge | Coordinates and identity | Partial | [Coordinates and Identity](MSTS-Coordinates-and-Identity) | Canonical tile/local terminology, serialized tuple variants, identity domains, orientation boundaries, normalization, and preservation rules; original matching tolerances and boundary behavior remain unresolved. |
| MSTS knowledge | References, collections, and graphs | Partial | [References, Collections, and Graphs](MSTS-References-Collections-and-Graphs) | Canonical reference domains, selectors, indices, sentinels, count metadata, ordering, ownership, graph links, resolution states, and preservation rules; producer-specific tolerance and repair behavior remain unresolved. |
| MSTS knowledge | Units and numeric values | Partial | [Units and Numeric Values](MSTS-Units-and-Numeric-Values) | Canonical numeric representation, field-specific quantity and unit semantics, conversions, precision, defaults, validation, and preservation rules; original field-level defaults and accepted suffixes remain incomplete. |
| MSTS knowledge | Flags, selectors, and enumerations | Partial | [Flags, Selectors, and Enumerations](MSTS-Flags-Selectors-and-Enumerations) | Canonical symbolic-value categories, field domains, unknown bits, packed-field arity, mask-preserving edits, validation, and preservation rules; many original bit maps and enum domains remain incomplete. |
| MSTS knowledge | Names and resource lookup | Partial | [Names and Resource Lookup](MSTS-Names-and-Resource-Lookup) | Canonical name categories, owning context, extension and case handling, variant/fallback layers, resolution states, and preservation rules; original lookup precedence remains incomplete across content families. |
| MSTS knowledge | Track database (`.tdb`) | Partial | [Track Database (.tdb)](MSTS-Track-Database) | Graph, vector sections, rail item schemas, and road-item relationships documented; one SCE text tile's 109 vector-section references were rechecked with correct field offsets. Whole-route unmatched-reference/tile-difference counts remain provisional; original MSTS tolerances are unresolved. |
| MSTS knowledge | Track sections (`tsection.dat`) | Partial | [Track Sections](MSTS-Track-Sections) | Global and dynamic-track grammars documented; local SCE/FCP2022 route samples show collection headers differ from explicit record counts, while small test files show empty collections. Header semantics, strictness, and producer-specific bounds remain unresolved. |
| MSTS knowledge | Route definition (`.trk`) | Partial | [Route Definition](MSTS-Route-Definition) | Root inventory, exact four-value `RouteStart`, 12-entry environment mapping, legacy controls, extensions, defaults, and database naming are documented; original requiredness, several units, selector meanings, and editor behavior remain incomplete. |
| MSTS knowledge | Path files (`.pat`) | Partial | [Path Files](MSTS-Path-Files) | Track data points, linked main/siding nodes, TDB resolution, preservation rules, and flag uncertainties are documented; original field requirements and editor tolerances remain incomplete. |
| MSTS knowledge | Activity files (`.act`) | Partial | [Activity Files](MSTS-Activity-Files) | Header/service relationships, event conditions/outcomes, embedded loose consists, horizontal speed-zone endpoints, failed-signal references, and platform passenger overrides are documented; an overnight AI-start workaround is reported only for Open Rails. Original requiredness, direction/anchor conventions, failure effects, override ranges, tolerances, and runtime conformance remain incomplete. |
| MSTS knowledge | Service files (`.srv`) | Partial | [Service Files](MSTS-Service-Files) | Nested stop templates, path/platform references, performance scale, and scheduled-instance ownership are documented; original units, world selectors, requiredness, and malformed-stop behavior remain incomplete. |
| MSTS knowledge | Traffic files (`.trf`) | Partial | [Traffic Files](MSTS-Traffic-Files) | External timed schedules versus activity performance records, service/start pairing, embedded player schedules, flat grouping, clock-time domains, parser differences, and one Open Rails overnight AI-start report are documented; original midnight/sentinel rules, UID allocation, duplicate handling, and malformed-group tolerance remain incomplete. |
| MSTS knowledge | Consist files (`.con`) | Partial | [Consist Files](MSTS-Consist-Files) | Ordered vehicle entries, basename/folder order, child UIDs, empty Flip markers, embedded versus external formations, load data, and service relationships are documented; original UID allocation, load, and metadata semantics remain incomplete. |
| MSTS knowledge | Vehicles and cab views (`.eng`, `.wag`, `.cvf`) | Partial | [Vehicles and Rolling Stock](MSTS-Vehicles-Rolling-Stock) | Shared physical/brake schema, engine-side air-supply records, profile-specific brake-notch examples, propulsion cores, steam auxiliaries, CVF variants, and the passenger-interior/Open Rails 3D-cab boundary are documented. Original pneumatic behavior/defaults, notch-function semantics, MSTS view/asset variants, and runtime conformance remain incomplete. |
| MSTS knowledge | Shape files (`.s`, `.sd`) | Partial | [Shape Files](MSTS-Shape-Files) | Shape geometry, LOD structure, optional descriptors, asset lookup, and preservation boundaries are documented; complete geometry, animation, texture-flag, and collision semantics remain incomplete. |
| MSTS knowledge | Texture files (`.ace`) | Partial | [Texture Files](MSTS-Texture-Files) | ACE container structure, surface formats, channels, mipmaps, compression, texture references, and preservation boundaries are documented; complete header, seasonal lookup, and original encoder semantics remain incomplete. |
| MSTS knowledge | Sound assets (`.sms`, `.wav`, `.ws`) | Partial | [Sound Assets](MSTS-Sound-Files) | Sound-management structure, WAV payloads, world-sound records, references, and preservation boundaries are documented; original trigger, codec, loop, and world-sound semantics remain incomplete. |
| MSTS knowledge | Track types (`ttype.dat`) | Partial | [Track Types](MSTS-Track-Types) | Count-led ordered track-sound tuples, numeric sound-region selection, SMS references, and Open Rails route selectors are documented; original lookup, tolerance, and listener behavior remain incomplete. |
| MSTS knowledge | Speedpost configuration (`speedpost.dat`) | Partial | [Speedpost Configuration](MSTS-Speedpost-Configuration) | Set inventory, shape-face tuples, text records, temporary-restriction shapes, and world/TDB copy boundaries are documented; original count, nesting, lookup, and editor behavior remain incomplete. |
| MSTS knowledge | Car-spawner configuration (`carspawn.dat`) | Partial | [Car-Spawner Configuration](MSTS-Car-Spawner-Configuration) | Base count-led list, shape/length tuples, `IgnoreXRotation`, Open Rails named lists, and world/RDB boundaries are documented; local authoring notes confirm duplicate-shape weighting and endpoint workflow but do not define the second numeric field, units, or runtime defaults. |
| MSTS knowledge | Route Editor reference files (`.ref`) | Partial | [Route Editor Reference Files](MSTS-Reference-Files) | Route-root naming, count-free object catalog, original object types and fields, selector grouping, resource-kind boundaries, and TSRE5 extensions are documented; envelope, extension provenance, and editor tolerance remain incomplete. |
| MSTS knowledge | Route Editor marker files (`.mkr`) | Partial | [Route Editor Marker Files](MSTS-Marker-Files) | Exact Unicode envelope, longitude/latitude/label/category grammar, decimal-degree conversion, optionality, and editor role are documented; malformed-input behavior and category appearance remain incomplete. |
| MSTS knowledge | Experimental validation | Partial | [Validation Experiments](MSTS-Validation-Experiments) | Reproducible protocols and matrices for static corpus checks and MSTS/Route Editor tests are documented; controlled execution results are not yet recorded. |
| MSTS knowledge | Hazard configuration (`.haz`) | Partial | [Hazard Configuration](MSTS-Hazard-Configuration) | Definition grammar, animation ranges, documented movement, worker alternative, resource indirection, and implementation disagreements; envelope and original-runtime confirmation remain open. |
| MSTS knowledge | Pickup authoring and configuration | Partial | [Pickup Configuration](MSTS-Pickup-Configuration) | Primary-era `BASE`/`ARM` shape conventions, catalog selectors, numeric category boundaries, world capacity versus TDB current content, and editor losses; the authoring note does not define serialized capacity units, flags, or animation controls. |
| MSTS knowledge | Gantry configuration (`gantry.dat`) | Partial | [Gantry Configuration](MSTS-Gantry-Configuration) | Nested catalog, styles, spacing/span distinction, community placement behavior, observed variants, and world boundaries; original tolerances and exact placement algorithm remain open. |
| MSTS knowledge | Signals and scripting | Partial | [Signals and Scripting](MSTS-Signals-and-Scripting) | Configuration and script-source grammar, documented language/operators, typed constant domains, query signatures and missing-match results, and placement links; runtime conformance, numeric encodings, rounding, and full extension vocabulary remain open. |
| MSTS knowledge | World files (`.w`) | Partial | [World Files](MSTS-World-Files) | Tile/object identity, shape-backed scenery, forests, transfer regions, track-bearing records, and major interactive schemas documented; local corpus audit and level-crossing authoring notes added. Collision flags, textureless forests, crossing numeric semantics, original defaults, and `.ws` coverage remain open. |
| Tooling | Toolbox | Partial | [[Toolbox]] | Page exists, but needs usage and workflow coverage. |
| Localization | Translations | Partial | [[Translations]] | Page exists, but needs contributor workflow and conventions. |
| News-linked feature | GameSave format | Planned | n/a | News item exists, but no dedicated deep-dive page yet. |
| News-linked feature | Multiplayer standalone server | Planned | n/a | Document startup modes, ports, and expected roles. |
| News-linked feature | Dispatcher View | Planned | n/a | Should explain view concepts, controls, and use cases. |

## Next documentation priorities

Deepen the existing signaling and operations schemas next. The initial route-support batch now includes gantry configuration; the experiments below support specific unresolved claims rather than blocking new documentation.

1. Confirm car-spawner second-value semantics/units, defaults, optional base-list records, and malformed endpoint behavior against original content or controlled MSTS/Route Editor experiments.
2. Refine TDB/world matching across object types, then test positional tolerances and Route Editor repair behavior against route content or controlled experiments; current SCE results are UID-only structural matches.
3. Confirm level-crossing timing, flags, count semantics, and `CrashProbability` numeric type against original content or controlled MSTS/Route Editor experiments; existing local notes describe editor workflow but not these fields.
4. Test malformed and producer-specific crossover pairs and shape mismatches against original content or controlled MSTS Route Editor experiments; TSRE5's `0.2` point-distance cutoff is implementation-specific.
5. Confirm pickup capacity units and flags, and sound-region tuple meanings and original placement rules, against primary notes, original content, or controlled MSTS experiments.
6. Confirm track-type lookup, speedpost count/nesting behavior, `.ref` envelope/extensions, and the route-support files' malformed-input behavior against original content or controlled MSTS experiments.
7. Execute the [validation experiments](MSTS-Validation-Experiments) for `tsection.dat` collection headers, empty collections, duplicate IDs, uncertain shape fields, and dynamic-track conversion against original content and the MSTS Route Editor.
8. Expand [[Toolbox]] and [[Translations]] into their canonical workflow pages.
9. Complete route-definition `.trk` coverage, including original-content field presence, units, and `RouteStart` behavior.
10. Add dedicated articles for GameSave format, Multiplayer Server, and Dispatcher View so news posts stop carrying long-term reference material.
