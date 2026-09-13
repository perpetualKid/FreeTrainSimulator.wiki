# MSTS names and resource lookup

MSTS content connects files and logical resources through strings whose interpretation depends on the referring field and its owning content context. A serialized value can be a filename, basename, folder/name pair, logical identifier, display label, mapping key, or include path. Equal strings do not necessarily identify the same resource, and different strings can resolve to the same file under case-insensitive or fallback rules.

This page defines shared terminology and a preservation-oriented model for named resources. File-specific pages remain authoritative for each field's expected resource type, roots, implied extension, variants, and lookup precedence.

**On this page**

- **Model:** [Terminology](#terminology) · [Named-resource model](#named-resource-model) · [Name categories](#name-categories)
- **Resolution:** [Owning context](#owning-context) · [Resolution process](#resolution-process) · [Resource families](#resource-families) · [Variants and fallbacks](#variants-and-fallbacks)
- **Use and preservation:** [Case, separators, and extensions](#case-separators-and-extensions) · [Resolution states](#resolution-states) · [Validation](#validation) · [Preservation rules](#preservation-rules)

## Terminology

| Term | Meaning |
| --- | --- |
| **Serialized name** | The exact source string used by a referring field. |
| **Logical identifier** | A name resolved through a field-specific collection or registry rather than directly as a filesystem path. |
| **Filename reference** | A serialized name intended to locate a file, with or without directory components or an extension. |
| **Basename reference** | A filename stem for which the extension or directory is supplied by context. |
| **Composite name** | Two or more serialized components that jointly identify a resource, such as vehicle folder plus vehicle basename. |
| **Owning context** | The referring file, record, content family, route, vehicle folder, and installation roots that constrain lookup. |
| **Lookup root** | A directory or logical namespace searched for a particular resource type. |
| **Candidate** | One possible target produced by applying field-specific lookup rules. |
| **Resolved path** | The actual filesystem path selected by a particular resolver. It is derived data, not a replacement for the serialized name. |
| **Variant context** | Season, weather, night, cab-light, interior, language, or producer state that can alter candidate selection. |
| **Fallback** | A secondary candidate tried when a preferred resource is unavailable. |
| **Canonical comparison key** | A derived case/separator form used by one platform or tool to compare candidates. It must not overwrite source spelling. |

## Named-resource model

A useful logical model is:

```text
NamedResourceReference (
    source-record-and-field
    serialized-components
    expected-resource-type
    owning-context
    implied-directory-and-extension
    variant-context
    ordered-candidates
    selected-target
    resolution-state
    resolver-and-provenance
)
```

This is documentation terminology, not an MSTS serialized block. It prevents several common category errors:

- treating a display name as a filename;
- resolving a route shape in `GLOBAL/SHAPES` merely because a same-named file exists there;
- appending `.wag` to an engine reference whose entry type implies `.eng`;
- replacing a serialized basename with an absolute machine path;
- collapsing two case-distinct files because the original Windows runtime was case-insensitive;
- treating a fallback selected by Open Rails or an editor as the original MSTS lookup contract;
- losing the season, weather, night, cab, or interior context used to select an alternative asset.

The reference-domain and resolution-state vocabulary extends [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]]. This page specializes it for string names, filesystem resources, and context-dependent lookup.

## Name categories

| Category | Recurring examples | Interpretation rule |
| --- | --- | --- |
| Display text | Route, activity, path, service, consist, station, and vehicle names | User-facing text unless another field explicitly uses it as an identifier. |
| Logical ID | `TrPathName`, service names, traffic names, signal type names | Resolved in a field-specific logical namespace; not automatically a filename. |
| Filename with extension | Shape, texture, sound, environment, or include references | Extension is part of the serialized value unless the field says otherwise. |
| Basename with implied extension | Route database basename, path/service/traffic references | Owning schema supplies the expected extension and directory. |
| Folder plus basename | Consist `EngineData` and `WagonData` | Components jointly resolve under `TRAINS/TRAINSET/<folder>/`. |
| Same-basename companion | Shape `.s` and optional descriptor `.sd` | Companion relationship is conventional; absence remains meaningful. |
| Mapping key | Route environment season/weather entry name | Selects a mapping entry whose value is another filename reference. |
| Include path | STF `include ( filename )` | Resolved relative to the including file in the examined parser behavior. |
| Encoded filename identity | World and terrain tile names | Decoded through a format-specific naming scheme, not ordinary resource search. |

Do not infer category from string shape alone. A value containing a dot can still be a logical ID, and a value without an extension can be either a basename or display text.

## Owning context

The same serialized filename can identify different resources depending on who refers to it. A complete context can include:

- installation content root;
- current route root and route database basename;
- global versus route-local asset family;
- referring file's directory;
- vehicle folder, cab-view folder, or shared trainset folder;
- expected resource type and implied extension;
- season, weather, day/night, cab-light, interior, or alternative-texture state;
- producer and runtime version;
- platform case-sensitivity and path rules.

Ownership is structural, not merely the directory in which a file happened to be found. Copying an asset into another searched directory can change which target resolves without changing the serialized reference.

Never publish local absolute paths as part of the format contract. Research tools can record private provenance separately, while public documentation uses content-relative examples.

## Resolution process

A preservation-oriented resolver should proceed in layers:

1. Preserve the exact serialized component or components before normalization.
2. Identify the source field and expected resource type.
3. Establish owning context and any selector or variant context.
4. Apply only field-specific extension and directory rules.
5. Generate candidates in a documented order without discarding alternatives.
6. Compare candidates according to the target platform's case and separator behavior.
7. Record every viable candidate and the reason one was selected.
8. Validate the selected target's type or envelope where practical.
9. Keep unresolved, ambiguous, wrong-type, and fallback resolutions distinct.

Resolution is not rewriting. A successful match must not replace `serialized-components` with the selected absolute or normalized path.

## Resource families

The following families demonstrate why no universal search path is safe:

| Referring context | Named resource | Commonly observed or implemented context | Evidence boundary |
| --- | --- | --- | --- |
| Route `.trk` | TDB/RDB basename | Route root plus `.tdb` or `.rdb` | Exact missing-file and extension behavior remains implementation-dependent. |
| Route `.ref` entry | Shape, hazard definition, or ACE texture selected by top-level type | Commonly route-local asset roots | The same `FileName` field changes resource type with `Static`, `Hazard`, or `Transfer`; exact original precedence remains unresolved. |
| World scenery object | Shape filename | Route `SHAPES/`; some `StaticFlags` behavior selects shared resources | Full original fallback precedence is unresolved. |
| World track object / global `TrackShape` | Shape filename | `GLOBAL/SHAPES/` | Route-specific extensions and replacements need producer-specific handling. |
| Shape | Texture names | Texture context supplied by route, global, terrain, vehicle, or cab owner | Same shape basename can occur under different owners. |
| Shape basename | Optional descriptor | Same directory and basename with `.sd` | Missing descriptor is valid in examined content; do not synthesize one. |
| Terrain descriptor | Terrain texture | Route `TERRTEX/` and field-selected shader slots | Seasonal and microtexture precedence remains incomplete. |
| Environment file | Texture and material names | Route environment/texture context | Water, sky, and weather layers can use different variant behavior. |
| Sound definition | WAV filename | Commonly relative to the SMS directory or owning sound root | Route, vehicle, and shared sound fallbacks differ by consumer. |
| Consist vehicle entry | Folder plus vehicle basename | `TRAINS/TRAINSET/<folder>/<name>.eng` or `.wag`, selected by entry type | Alternate locations and original case behavior need testing. |
| Service/activity/traffic | Path, consist, service, or traffic logical name | Route operations directories or shared consist directory | Embedded versus external forms and name/filename equivalence vary. |
| Vehicle definition | Shape, sound, cab, freight animation | Vehicle folder plus specialized subdirectories or shared roots | Cab, interior, night, and light fallback rules remain incomplete. |
| Route configuration | Signal script, shape, sound, gantry, speedpost, or traffic-list name | Route-local and sometimes global configuration or asset roots | Replacement versus overlay behavior must be documented per subsystem. |

The independent TSRE5 implementation visibly assigns different roots by object family: route scenery uses route `SHAPES`, track objects use `GLOBAL/SHAPES`, forest and transfer objects use route texture resources, and consist entries combine a trainset folder with an implied `.eng` or `.wag` extension. This corroborates context-dependent lookup, not a complete MSTS precedence table.

## Variants and fallbacks

Variant selection is a separate layer from base resource identity. Recurring contexts include:

- route environment selection by season and weather;
- shape descriptor alternative-texture flags;
- seasonal and snow terrain textures;
- cab `NIGHT` and `CABLIGHT` assets;
- vehicle interior and passenger-view assets;
- language or producer-specific alternatives;
- later implementation formats, such as a DDS fallback for an ACE texture.

Keep the base serialized name, variant selector, generated candidate, and selected fallback separately. TSRE5, for example, lowercases texture lookup keys and can substitute `.dds` when an `.ace` file is absent. That is TSRE5/Open Rails compatibility behavior, not evidence that original MSTS performs the same substitution.

A fallback can make content runnable while hiding a missing preferred asset. Validators should report both the successful fallback and the unavailable preferred candidate.

## Case, separators, and extensions

Original MSTS runs on Windows, where ordinary file lookup is usually case-insensitive. Content can nevertheless contain case differences, mixed separators, duplicate case variants, and strings that become distinct on Linux or another case-sensitive platform.

Preserve:

- original case and Unicode spelling;
- slash or backslash spelling when lossless text retention is required;
- quotes and relative components at the serialization layer;
- explicit versus implied extension;
- folder and basename as separate components when serialized separately.

Use normalized separators and case-folded keys only for comparison. Detect multiple case-insensitive matches as ambiguous rather than selecting whichever directory enumeration returns first.

Do not append or replace an extension until the source field establishes that behavior. `EngineData` and `WagonData` provide a strong field-specific example; arbitrary strings do not.

## Resolution states

Use the shared reference states with additional filesystem detail:

| State | Meaning |
| --- | --- |
| **Absent** | The optional name field was not serialized. |
| **Empty** | The field was present with an empty string or empty component. |
| **Resolved preferred** | The first supported candidate exists and has the expected type. |
| **Resolved fallback** | A secondary candidate was selected; the preferred candidate remains unavailable. |
| **Resolved with case difference** | A target matched only after platform-specific case folding. |
| **Resolved with type mismatch** | A candidate exists but has the wrong file type, envelope, or logical role. |
| **Ambiguous** | More than one candidate satisfies the applicable rules. |
| **Missing** | The lookup context is available but no candidate exists. |
| **Unavailable context** | Required route, installation, mapping, or owner information is unavailable. |
| **Unsupported rule** | The name and context are preserved, but the producer-specific lookup rule is not implemented. |

These states describe one resolver in one environment. A reference can resolve on Windows and remain missing or ambiguous on a case-sensitive filesystem.

## Validation

A named-resource validator should:

1. identify the exact source field and preserve all serialized components;
2. distinguish display text, logical ID, filename, basename, composite name, mapping key, and encoded filename;
3. establish expected resource type and owning context;
4. apply documented directory, extension, variant, and fallback rules in order;
5. retain all candidates and report ambiguity, case-only matches, and fallbacks;
6. validate target type separately from target existence;
7. distinguish missing context from a genuinely missing resource;
8. detect path traversal or absolute paths without silently rewriting historical content;
9. avoid publishing private absolute paths in reports or documentation;
10. reserve original MSTS precedence and fallback claims for primary documentation, observed content, or controlled experiments.

## Preservation rules

- Preserve raw strings, component boundaries, case, separators, extension spelling, quoting, and source order.
- Keep logical IDs and display labels distinct from filenames.
- Keep the serialized reference separate from normalized keys, candidate paths, and the selected target.
- Preserve owning and variant context with every resolution result.
- Do not replace a missing preferred reference with its fallback in source data.
- Preserve ambiguous and wrong-type candidates for diagnostics.
- Do not absolutize relative references or embed machine-specific content roots.
- Do not flatten route-local and global namespaces into one collection.
- Do not infer same-resource identity from basename equality alone.
- Treat resolution, portability repair, and source rewriting as separate operations.

## Open questions

- Establish original MSTS lookup precedence for every route, vehicle, cab, shape, texture, sound, and configuration family.
- Confirm extension inference and name-versus-filename rules for activities, services, traffic, paths, and consists.
- Measure original MSTS and editor case, separator, relative-component, and duplicate-match behavior.
- Document route-local replacement versus overlay semantics for signals, track sections, and other configuration files.
- Resolve seasonal, snow, night, cab-light, interior, and alternative-texture candidate order.
- Confirm shared versus route-local sound fallback and WAV resolution from nested SMS references.
- Test missing preferred resources when later implementations provide a fallback format or location.
- Catalog producer-specific aliases without promoting them to universal MSTS rules.

## Sources

- [[MSTS content|MSTS-Content]]: installation tree, content families, and evidence model.
- [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]]: reference domains, filename references, resolution states, ownership, and unresolved targets.
- [[Kuju structured file format|MSTS-Kuju-Format]]: quoted strings, concatenation, and relative `include` behavior.
- [TSRE5 `WorldObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/WorldObj.cpp), [`Consist.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Consist.cpp), [`ShapeLib.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ShapeLib.cpp), [`TexLib.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TexLib.cpp), and [`MstsSoundDefinition.cpp`](https://github.com/GokuMK/TSRE5/blob/master/MstsSoundDefinition.cpp): independent resource-root, implied-extension, separator, case-key, fallback, and relative-sound behavior.
- [[Shape files|MSTS-Shape-Files]], [[texture files|MSTS-Texture-Files]], and [[sound assets|MSTS-Sound-Files]]: asset references and lookup uncertainties.
- [[Consist files|MSTS-Consist-Files]], [[vehicles and rolling stock|MSTS-Vehicles-Rolling-Stock]], [[activity files|MSTS-Activity-Files]], [[service files|MSTS-Service-Files]], and [[traffic files|MSTS-Traffic-Files]]: composite vehicle names and operational logical references.
- [[Route definition|MSTS-Route-Definition]], [[environment files|MSTS-Environment-Files]], [[signals and signal scripting|MSTS-Signals-and-Scripting]], and [[track sections|MSTS-Track-Sections]]: route basenames, mappings, configuration namespaces, and global/route resource contexts.