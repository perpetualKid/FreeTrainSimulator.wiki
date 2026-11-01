# Microsoft Train Simulator content

This section preserves technical knowledge about Microsoft Train Simulator (MSTS) content: how an installation is organized, how its file formats are encoded, and what the records in individual file types mean. It describes the legacy formats as they exist in real content, including known variations and unresolved details. It is separate from [[Free Train Simulator content storage|Content-Storage]], which describes the newer internal storage used by Free Train Simulator (FTS).

**On this page**

- **Scope:** [Scope](#scope) · [Content tree](#content-tree) · [Content families](#content-families)
- **Relationships and method:** [Key relationships](#key-relationships) · [Documentation conventions](#documentation-conventions) · [Evidence and confidence](#evidence-and-confidence)
- **Roadmap:** [Documentation roadmap](#documentation-roadmap) · [Sources and provenance](#sources-and-provenance)

## Scope

The documentation is organized in three layers:

1. **Content layout and relationships** describe where files are found and how routes, rolling stock, activities, and shared assets refer to one another.
2. **Shared foundations** describe serialization, coordinates, identity, references, collections, graphs, numeric values, symbolic values, and named-resource lookup. The canonical pages are the [[Kuju structured file format|MSTS-Kuju-Format]], [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]], [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]], [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]], [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]], and [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].
3. **File schemas** describe the purpose, records, references, and observed variants of a particular file type, starting with the [[track database (`.tdb`)|MSTS-Track-Database]].

This distinction matters because a filename extension does not identify an encoding by itself. Many MSTS content types use the same token-and-block structure, while each file type defines its own vocabulary and relationships.

## Content tree

An MSTS-compatible content root normally has four principal directories:

```text
<content root>/
|-- GLOBAL/
|   |-- SHAPES/
|   |-- TEXTURES/
|   `-- tsection.dat
|-- ROUTES/
|   `-- <route>/
|       |-- ACTIVITIES/
|       |-- ENVFILES/
|       |-- PATHS/
|       |-- SERVICES/
|       |-- SHAPES/
|       |-- SOUND/
|       |-- TERRTEX/
|       |-- TEXTURES/
|       |-- TILES/
|       |-- TRAFFIC/
|       |-- WORLD/
|       |-- <route>.trk
|       |-- <route>.tdb
|       `-- <route>.rdb
|-- SOUND/
`-- TRAINS/
    |-- CONSISTS/
    `-- TRAINSET/
        `-- <vehicle>/
```

The tree is a conceptual map, not a claim that every directory or file is mandatory for every route. Content often depends on shared files under `GLOBAL`, `SOUND`, or another installed package. Case is usually insignificant on the original Windows platform but can become significant when content is used on other operating systems.

## Content families

| Family | Typical files | Role |
| --- | --- | --- |
| Installation-wide data | `GLOBAL/tsection.dat`, global shapes and textures | Shared track geometry and assets. |
| Route definition | `.trk`, `.tdb`, `.rdb`, route `tsection.dat` | Route metadata, rail and road networks, and route-specific track sections. |
| Route world | `.w`, `.t`, `_*.raw`, `.env` | Placed objects, terrain metadata and samples, and visual environment data. |
| Operations | `.act`, `.pat`, `.srv`, `.trf` | Activities, paths, services, and traffic definitions. |
| Rolling stock | `.eng`, `.wag`, `.con`, `.cvf` | Vehicle physics and appearance, consists, and cab views. |
| Assets | `.s`, `.sd`, `.ace`, `.sms`, `.wav` | Shapes, shape descriptors, textures, sound scripts, and audio. |
| Route configuration and authoring | `sigcfg.dat`, `sigscr.dat`, `speedpost.dat`, `ttype.dat`, `carspawn.dat`, `.ref`, `.mkr` | Signals, scripts, signs, track sounds, traffic and placement catalogs, geographic guide markers, and other route-level definitions. |

## Key relationships

- A route's `.trk` file supplies route metadata and the base filename used to locate files such as its `.tdb`.
- The track database describes the rail network as nodes and track items. Its vector sections refer to section and shape indices defined by global and route-specific `tsection.dat` files.
- [[World files|MSTS-World-Files]] place visible track shapes and other objects by tile. Track database records retain cross-references to world tiles and tile-local object identifiers.
- [[Terrain files|MSTS-Terrain-Files]] store each tile's sample metadata, raw elevation and flags, patch materials, and water heights under `TILES/` or `LO_TILES/`.
- [[Environment files|MSTS-Environment-Files]] define sky, lighting, weather, and layered water appearance selected through the route definition and activity season/weather values.
- Paths locate their points in the same tile-based coordinate system and are resolved against the track database.
- Activities refer to services, traffic, paths, consists, and rolling stock, so a single runnable activity crosses both the route and `TRAINS` trees.

These relationships mean that documenting files independently is not sufficient. Each schema page should state both its serialized records and its references to other content.

## Documentation conventions

Each file-schema page should include:

- purpose and usual location;
- text, binary, compressed, and character-encoding variants;
- top-level grammar and record inventory;
- field meanings, units, defaults, and index bases;
- references to other files and runtime objects;
- invariants and consistency rules;
- differences between MSTS, Open Rails, and FTS;
- unknown or inferred fields, clearly marked as such;
- provenance: source code, public documentation, and observed sample files.

Field names should preserve their spelling in the source format, including historical misspellings. Explanations should distinguish verified behavior from interpretation. Examples should be minimal and should not reproduce non-redistributable content.

## Evidence and confidence

No single source is a complete MSTS specification. In particular, source code proves what one implementation reads or writes, but not necessarily what MSTS requires. Claims in this knowledge base should identify their strongest evidence using these labels:

| Label | Evidence | Appropriate use |
| --- | --- | --- |
| **Primary documentation** | Microsoft/Kuju manuals, SDK material, and files distributed with MSTS | Intended behavior, terminology, and editor workflows. Original documentation is often silent about serialized field layouts. |
| **Observed content** | Original MSTS files and independently produced route or vehicle corpora | Values and structures known to occur. Record the producer and sample size where possible. |
| **Experimental** | Repeatable tests with MSTS or its editors, such as removing or changing one file while holding others constant | Runtime behavior and cross-file dependencies. Record the MSTS version and procedure. |
| **Independent implementation** | Parsers and editors without shared code ancestry | Corroboration of field layouts and semantics. Agreement is stronger evidence than copied implementations. |
| **Derived implementation** | FTS, Open Rails, forks, and other implementations that share parser ancestry | Accepted syntax and current compatibility behavior, but not independent confirmation. |
| **Community documentation** | Tutorials, technical notes, and forum research | Valuable recovered knowledge whose claims should be corroborated where practical. |
| **Inference** | A conclusion derived from names, values, code behavior, or correlations | A working hypothesis, always marked as inferred and accompanied by a way to test it. |

When sources disagree, document the disagreement instead of selecting a value silently. Prefer a stable original URL, then a preservation URL such as the Internet Archive. Record author, title, version or date, access date for mutable pages, and the section or page supporting the claim.

### Research workflow

1. Locate original Microsoft/Kuju documentation and preserved copies.
2. Collect focused community research and experiments from long-running MSTS archives.
3. Compare at least one implementation outside the FTS/Open Rails lineage where available.
4. Test uncertain fields against a legally usable corpus of original and community content.
5. Publish facts, variants, conflicts, and unknowns separately; retain raw unknown fields for round trips.

This process is intentionally evidence-first. Reverse-engineered knowledge is welcome, but its provenance and confidence must remain visible to future readers.

The wiki is the canonical home for MSTS format and domain knowledge. The source repository should retain only implementation-critical notes about FTS behavior, invariants, diagnostics, and review hooks; those notes link to the relevant wiki page instead of duplicating its schema. Source code establishes FTS behavior, not an original MSTS requirement. When code or tests reveal a broader compatibility claim, document it on the wiki with its evidence, producer/version scope, and remaining uncertainty.

## Documentation roadmap

| Topic | Priority | State |
| --- | --- | --- |
| [Kuju structured file format](MSTS-Kuju-Format) | Shared serialization foundation | Partial; text/binary structure is documented, with envelope details still open. |
| [Coordinates and identity](MSTS-Coordinates-and-Identity) | Shared spatial and reference foundation | Initial canonical terminology, tuple catalog, identity domains, normalization, and preservation rules documented; boundary behavior and matching tolerances remain open. |
| [References, collections, and graphs](MSTS-References-Collections-and-Graphs) | Shared relationship foundation | Initial canonical terminology for reference domains, selectors, index bases, sentinels, count metadata, ordering, ownership, graph links, resolution states, and preservation rules. |
| [Units and numeric values](MSTS-Units-and-Numeric-Values) | Shared numeric foundation | Initial canonical terminology for lexical forms, quantities, explicit and implied units, conversion provenance, precision, numeric states, validation, and lossless preservation. |
| [Flags, selectors, and enumerations](MSTS-Flags-Selectors-and-Enumerations) | Shared symbolic-value foundation | Initial canonical terminology for flag words, packed fields, enumerations, selectors, boolean-like values, unknown bits, mask-preserving edits, and validation. |
| [Names and resource lookup](MSTS-Names-and-Resource-Lookup) | Shared named-resource foundation | Initial canonical terminology for name categories, owning context, candidate generation, case and extension handling, variants, fallbacks, resolution states, and lossless preservation. |
| [Track database (`.tdb`/`.rdb`)](MSTS-Track-Database), [`tsection.dat`](MSTS-Track-Sections), and [world files](MSTS-World-Files) | Route-network foundation | Partial; broad schemas and relationships are documented, with field-level unknowns retained. Added local Route Editor evidence for crossing operation and version-specific TSRE5 crossover/sound-region placement thresholds; neither defines original tolerances. |
| [Route definition (`.trk`)](MSTS-Route-Definition) and [path files (`.pat`)](MSTS-Path-Files) | Route entry and network consumers | Partial; deepen original-content records, flags, units, and variants. |
| [Activities](MSTS-Activity-Files), [services](MSTS-Service-Files), [traffic](MSTS-Traffic-Files), and [consists](MSTS-Consist-Files) | Operations | Partial; event triggers/outcomes, service/schedule grammars, embedded formations, speed-zone endpoints, failed signals, and passenger overrides are expanded. A community report records a +86400-second overnight AI-start workaround in Open Rails 3190 only; original MSTS acceptance, other schedule rollover/sentinel semantics, direction/anchor conventions, override ranges, metadata, and conformance remain open. |
| [Vehicles and cab views](MSTS-Vehicles-Rolling-Stock) | Rolling stock | Partial; shared physical/brake schema, engine-side air-supply records, profile-specific notch examples, diesel/electric/steam core, steam auxiliaries, community-BNF `.cvf` per-control shapes, public CVF variants, and the passenger-interior / Open Rails 3D-cab boundary are documented. Next: establish original pneumatic and notch semantics and MSTS view/asset variants; steam subsystems and brake-model conformance remain open. |
| [Shapes](MSTS-Shape-Files), [textures](MSTS-Texture-Files), and [sound](MSTS-Sound-Files) | Assets | Partial; `.ws` world-sound records are now compared across a local route corpus and independent TSRE5 and derived FTS/Open Rails models. Continue with original sound-source/region semantics, SMS/WAV behavior, shape animation, materials, ACE details, and lookup rules. |
| [Signals and signal scripts](MSTS-Signals-and-Scripting) | Route signaling subsystem | Partial; head-display grammar, resources, aspect mappings, script declarations, language/operator families, typed constants, and query contracts are documented. An FTS runtime profile now records integer evaluation, rounded-comparison aliases, query fallbacks, duplicate association handling, and update scheduling; original MSTS conformance remains untested. A route/world corpus increment records scoped scenery and TDB/world observations; original behavior remains unverified. |
| [Terrain files](MSTS-Terrain-Files) and [environment files](MSTS-Environment-Files) | Route terrain and visual environment | Partial; first editions cover tile bundles, metadata, samples, patches, textures, water, sky, weather, wind, and selection relationships. Auxiliary buffers, flags, shader semantics, and several units remain open. |
| [Track types](MSTS-Track-Types), [speedpost configuration](MSTS-Speedpost-Configuration), [car-spawner configuration](MSTS-Car-Spawner-Configuration), [Route Editor reference files](MSTS-Reference-Files), [marker files](MSTS-Marker-Files), [hazard configuration](MSTS-Hazard-Configuration), [pickup authoring](MSTS-Pickup-Configuration), and [gantry configuration](MSTS-Gantry-Configuration) | Route configuration and authoring support | Partial; local authoring guidance records car-spawner endpoint flow and intentional duplicate-shape weighting; observed catalogs also carry an undocumented second numeric value. TDB/world identity evidence and the 84-file route `tsection.dat` comparison are documented. In one PRR copy, three paths with missing route-section definitions were not referenced by sampled TDB vector fields or the full packed-world `Dyntrack.SectionIdx` scan. Their origin remains unresolved: the preserved public package exposes only a large installer, and no independently comparable route copy was located. |
| Ancillary and producer-specific formats | Preservation completeness | Planned; catalog editor outputs, backups, package metadata, overlays, and extensions. |

Corpus observations and controlled experiments support individual claims when useful, but they are not a separate prerequisite for progressing this roadmap. Publish known structure, variants, conflicts, and unknowns with evidence labels rather than waiting for runtime confirmation.

## Sources and provenance

The [[MSTS research source register|MSTS-Research-Sources]] records document identity, preservation status, page-level evidence, and unresolved provenance. The initial catalog spans several kinds of evidence:

- **Primary-era documentation:** a locally preserved collection of 2001 Train Simulator authoring notes covers binary conversion, routes, shapes, textures, signals, rolling stock, and related Editors & Tools workflows. Their titles and contents are strong technical evidence, but publisher and distribution provenance still need verification before every document is labeled Microsoft/Kuju documentation.
- **Community documentation and experiments:** Jim Ward, [Explaining MSTS' Route Folder Structure](https://trainsimulator.org/steam4me/tutorials/rt_fold.html) (22 April 2002; preserved Steam4me copy updated 19 April 2010), and [What Folders Do What in MSTS](https://trainsimulator.org/steam4me/tutorials/how_msts_folders_work.html) (22 January 2002; preserved copy updated 12 April 2010).
- **Community reverse engineering:** Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf), preserved in the UKTrainSim archive. The local and public copies are byte-identical. On page 2, the primer explicitly notes that the TDB syntax rules were not published as part of the MSTS documentation.
- **Independent implementation:** [TSRE5](https://github.com/GokuMK/TSRE5), an MSTS/Open Rails route editor with its own TDB and text-file reader/writer implementation.
- **Community-maintained data:** the [standardized global `tsection.dat`](https://github.com/perpetualKid/tsection.dat), including its compatibility history and index-allocation practices.
- **Derived implementations:** [Free Train Simulator](https://github.com/perpetualKid/FreeTrainSimulator) and [Open Rails](https://github.com/openrails/openrails), especially their MSTS format and parser modules.
- **Compatibility documentation:** Open Rails, [Use of MSTS Files](https://open-rails.readthedocs.io/en/latest/compatibility.html), for the content tree and compatibility context.

Source code is evidence of what a particular implementation accepts; it is not automatically a complete specification of what MSTS writes. Where implementations differ or knowledge remains incomplete, the wiki records that explicitly.