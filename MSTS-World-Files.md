# World files (`.w`)

An MSTS world file records the objects placed on one route tile. It supplies visible scenery, static and dynamic track objects, signals, platforms, sidings, roads, and other interactive objects. Terrain elevation and texture data are stored separately under `TILES`; a missing `.w` file can therefore leave the terrain visible while removing the placed objects on it.

The documented schema covers file and object identity, placement, shape-backed scenery, forests, transfer regions, `TrackObj`, `Dyntrack`, signals, speedposts, level crossings, platforms, sidings, pickups, hazards, sound regions, and road car spawners, together with their relationships to the [[track database|MSTS-Track-Database]] and [[track section database|MSTS-Track-Sections]].

Route [[`.ref` files|MSTS-Reference-Files]] are authoring catalogs that tell the Route Editor which object type and resource to offer. Selecting a catalog entry creates a separate world-file placement; the catalog record is not the placed object and is not a live reference from it. Geographic [[`.mkr` files|MSTS-Marker-Files]] are guide overlays and create neither world objects nor track items.

**On this page**

- **Foundations:** [Location and tile filename](#location-and-tile-filename) · [Serialization](#serialization) · [Top-level records](#top-level-records) · [Shared object fields](#shared-object-fields)
- **Object schemas:** [Shape-backed scenery](#shape-backed-scenery-objects) · [Forest objects](#forest-objects) · [Transfer objects](#transfer-objects) · [Static track objects](#static-track-objects) · [Dynamic track objects](#dynamic-track-objects)
- **Interactive objects:** [Signal objects](#signal-objects) · [Speedpost objects](#speedpost-objects) · [Level-crossing objects](#level-crossing-objects) · [Platform and siding objects](#platform-and-siding-objects) · [Pickups, hazards, and sound regions](#pickups-hazards-and-sound-regions) · [Road car-spawner objects](#road-car-spawner-objects)
- **Integration:** [TDB and world consistency](#tdb-and-world-consistency) · [Open Rails world overlays](#open-rails-world-overlays) · [Validation](#validation-checklist) · [Implementation evidence](#implementation-evidence) · [Open questions](#open-questions) · [Sources](#sources)

## Location and tile filename

World files normally reside in:

```text
ROUTES/<route>/WORLD/w<signed-X><signed-Z>.w
```

Each coordinate is a sign followed by six decimal digits. For example, `w-011283+014482.w` identifies tile X = -11283 and tile Z = 14482. The basename without `.w` is therefore 15 characters and the complete filename is 17 characters.

An ordinary MSTS world tile is 2048 metres square. `Position` coordinates are local to the tile and are measured from its centre. A normalized local X or Z coordinate is consequently in the half-open range from -1024 m to 1024 m, subject to boundary conventions and floating-point tolerance. The same absolute point can be represented relative to an adjacent tile, so validators should normalize before comparing positions. Preserve the source token separately from such comparisons as described in [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].

Do not confuse world filenames with the encoded terrain-tile basenames used for `.t` and related files. They address the same route grid through different naming schemes.

See [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]] for the shared tile/local terminology, location-record catalog, identity domains, and preservation rules used across route, path, world, terrain, and track-database files.

## Serialization

World files use the [[Kuju structured file format|MSTS-Kuju-Format]]. A normal Unicode text file begins:

```text
SIMISA@@@@@@@@@@JINX0w0t______

Tr_Worldfile (
    object-type ( ... )
    object-type ( ... )
)
```

Binary and compressed world files also occur. The preserved authoring note *How to Convert Files to Binary Format* states that world files could be converted with `ffeditc` for smaller, faster distribution while editable source text should be retained. FTS opens `.w` files through the shared structured-block reader, which handles text, binary, and compressed envelopes before exposing the same object blocks.

Binary world tokens require the world-file token offset described on the Kuju-format page. A parser must identify the envelope and content family before interpreting raw token numbers.

## Top-level records

The root block is `Tr_Worldfile`. It contains object blocks and a small amount of file-level metadata. `Tr_Watermark` changes the current static detail level applied to following objects until another watermark appears.

Known MSTS object families include:

| Token | General role |
| --- | --- |
| `Static`, `CollideObject`, `Gantry` | Ordinary placed shapes and collision-aware variants. |
| `TrackObj` | Placed static track shape resolved through global `tsection.dat`. |
| `Dyntrack` | Placed dynamic track with five inline geometry slots. |
| `Signal`, `Speedpost` | Rail-operational objects linked to TDB track items. |
| `Platform`, `Siding` | Station or siding markers linked to pairs of TDB track items. |
| `LevelCr` | Level crossing with rail and/or road item references. |
| `Pickup`, `Hazard` | Interactive trackside objects linked to TDB items. |
| `CarSpawner` | Road traffic source/path object linked to road data. |
| `Forest`, `Transfer` | Procedural forest area and transfer region. |

`VDbIdCount` and `ViewDbSphere` also occur at file level. Their complete role in MSTS view-database culling is not documented in this slice. Unknown top-level records must be retained for round trips rather than discarded merely because a simulator does not use them.

The similarly named `.ws` file is a separate world-sound file rooted at `Tr_Worldsoundfile`; it can contain `Soundsource` and `Soundregion` records but is not a binary or alternate form of `.w`. A `.ws` sound region's shared placement fields and TDB links are described separately in [[sound assets|MSTS-Sound-Files#world-sound-files]].

## Shared object fields

Interpret object flag words and selector values through [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]], and resolve `FileName` values through [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

Most world object blocks can contain these common records:

| Record | Serialized value | Meaning |
| --- | --- | --- |
| `UiD` | unsigned integer | Object identifier within this world tile. |
| `FileName` | string | Shape or other resource selected by the object subtype. |
| `Position` | X, Y, Z floats | Translation relative to the centre of the tile. |
| `QDirection` | X, Y, Z, W floats | Quaternion orientation. |
| `Matrix3x3` | nine floats | Rotation/orientation matrix used by some objects instead of `QDirection`. |
| `StaticFlags` | bit flags | Rendering/editor flags; individual bits need separate documentation. |
| `VDbId` | unsigned integer | Reference into view-database metadata; exact lifecycle remains incomplete. |
| `StaticDetailLevel` | integer | Explicit object detail level where present. |

`UiD` is not globally unique across a route. `(tile X, tile Z, UiD)` is the usual cross-file lookup tuple, but a local SCE world-file sample contains the same tuple on a `TrackObj` and a separate `Static`. Retain the top-level object type and report ambiguous matches rather than collapsing every object into a dictionary keyed only by tile and UID. This one community-content observation does not establish whether the duplicate is accepted by MSTS or is an authoring error.

This scalar world-object `UiD` must not be confused with a TDB node's compound `UiD (...)` record. The TDB record includes the world tile and world-object ID, an unresolved integer, a second tile/local position, and direction values. Its world-object component is what resolves to `UiD` in the target `.w` file.

World `TrItemId` records add another identity form: a database selector plus an item ID in that selected database. See [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]] for the shared reference-domain, selector, ownership, cardinality, and resolution terminology.

### Coordinate conversion

MSTS and graphics libraries do not necessarily use the same handedness. Both FTS and TSRE5 negate the serialized Z component when converting world positions and quaternion orientations into their internal graphics coordinates, then reverse that conversion when writing. This is implementation evidence for a handedness boundary, not permission to rewrite signs in the serialized format.

A preservation model should retain serialized `Position`, `QDirection`, and `Matrix3x3` values separately from any converted runtime matrix. Quaternion signs are also non-unique: $q$ and $-q$ represent the same rotation. Semantic comparison should account for that while lossless round trips preserve the original components.

## Shape-backed scenery objects

`Static`, `CollideObject`, and `Gantry` are distinct top-level object tokens that place route shape files. The examined implementations agree on their shared placement payload but do not establish that the three object types are semantically interchangeable in MSTS.

```text
Static (
    UiD ( object-id )
    FileName ( shape-file.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)

CollideObject (
    UiD ( object-id )
    CollideFlags ( flags )
    CollideFunction ( value )
    FileName ( shape-file.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)

Gantry (
    UiD ( object-id )
    FileName ( shape-file.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The order and presence of common records can vary, and `Matrix3x3` can supply orientation instead of `QDirection`. `FileName` resolves under the route `SHAPES` directory unless a supported `StaticFlags` convention selects a shared resource. Preserve the top-level object token even when a renderer uses the same shape-loading path for all three types.

TSRE5 independently parses and writes `CollideFlags` and optional `CollideFunction` for `CollideObject`. It uses bit 1 (`0x2`) of `CollideFlags` as a collision-disable switch and distinguishes function value 1 from other enabled values in its editor collision model. The complete MSTS bit layout, function enumeration, defaults, and runtime effects remain unresolved, so both numeric records must be retained without normalization. The current FTS/Open Rails world parser routes `CollideObject` through its ordinary static-object model and skips these two records; that is an implementation coverage gap, not evidence that the records are dispensable.

A 2016 Elvas Tower discussion reports observed `CollideFlags` changes during Route Editor saves, including a `0x200` bit appearing after a second save. The participants explicitly say they do not know why; another post reports different bits when converting `Static` to `CollideObject` than when placing a collision object directly. Treat this as an unresolved community observation, not a rule for setting or clearing flags.

Neither examined lineage exposes a gantry-specific child record in a world object. TSRE5 parses and writes `Gantry` through its static-shape class while retaining the top-level token. FTS/Open Rails parses it through a basic object class with an explicit TODO for real gantry handling. This supports the shared child layout only; it does not prove that MSTS assigns no special placement, electrification, or editor semantics to the object type. Route [[gantry configuration|MSTS-Gantry-Configuration]] and its `GantrySet`/`GantryTable` records are a separate authoring schema, not children of the world `Gantry` block.

## Forest objects

A `Forest` defines a rotated rectangular area populated with procedurally rendered tree billboards:

```text
Forest (
    UiD ( object-id )
    TreeTexture ( texture-file.ace )
    ScaleRange ( minimum-scale maximum-scale )
    Area ( width depth )
    Population ( tree-count )
    TreeSize ( width height )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

| Record | Implementation-supported interpretation |
| --- | --- |
| `TreeTexture` | Route texture used for the tree billboards. It is a texture name, not a shape filename. |
| `ScaleRange` | Two dimensionless scale factors. FTS/Open Rails selects a random value between them for each tree and multiplies both `TreeSize` dimensions by it. TSRE5 retains both values but its examined renderer does not apply them. |
| `Area` | Width and depth of the local rectangular population area. Both lineages use these as world-space horizontal dimensions, supporting metres as the runtime interpretation. |
| `Population` | Number of candidate tree placements generated within the area. Implementations use an integer count; TSRE5 stores it in a floating member but reads the binary token as an unsigned integer and writes its numeric value. |
| `TreeSize` | Base billboard width and height. Both lineages use these as world-space dimensions, supporting metres as the runtime interpretation. |

Both runtimes distribute trees across `Area`, rotate the area by the world orientation, and project individual trees onto terrain. Their exact random generator, seed, track-clearance behavior, billboard geometry, and rendering omissions are implementation behavior rather than serialized MSTS requirements.

FTS/Open Rails sets an internal `IsYard` property when `TreeTexture` is absent and omits such records from ordinary forest rendering. TSRE5 instead represents a missing texture as an empty string and can write a `Forest` without `TreeTexture`. This is evidence for a recognized textureless variant, but the original MSTS meaning of that variant, the term "yard," and the required remaining fields are not yet confirmed. Preserve omission separately from an explicitly empty string.

The local SCE route copy contains 300 `Forest` records: 287 have `TreeTexture` and 13 omit it, while all 300 retain `Area`, `ScaleRange`, `Population`, and `TreeSize`. A second route copy contains 62,147 forest records, all with `TreeTexture`. The counts establish that omission occurs in one observed producer corpus, not why it occurs or whether original MSTS renders it as a yard. The Steam4me community tutorial *Creating Forests in MSTS Route Editor* describes authoring forest definitions through `FORESTS.DAT`, their appearance in a world file after placement, and the texture's seasonal-folder requirements; it does not resolve the textureless variant.

## Transfer objects

A `Transfer` places one texture over a rotated rectangular region of terrain:

```text
Transfer (
    UiD ( object-id )
    Width ( width )
    Height ( depth )
    FileName ( texture-file.ace )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

Despite the record names, the derived FTS/Open Rails and independent TSRE5 renderers use `Width` and `Height` as the two horizontal dimensions of a terrain-following rectangle, not as horizontal width plus vertical elevation. Their geometry supports metres as the runtime interpretation. `FileName` identifies a route texture, not an `.s` shape; implementations resolve it through the route texture resources and map it across the rectangle.

TSRE5 initializes newly created transfer regions to width 10, height 10, and texture `shadwrct.ace`. These are editor defaults, not established MSTS serialization defaults. FTS/Open Rails has no equivalent parser defaults: omitted dimensions remain zero in its model. Preserve absent records, explicit zeroes, and producer defaults as distinct states. The implementation renderers tessellate the rectangle against terrain, but tessellation spacing and seasonal-texture selection are runtime details rather than fields in this world-object grammar.

All 29 `Transfer` records in the sampled SCE route include `Width`, `Height`, and `FileName`; the other sampled route contains no `Transfer` records. This is a small observed-content result and does not establish field requiredness or editor defaults.

## Static track objects

`TrackObj` places a track shape already defined by global `tsection.dat`:

```text
TrackObj (
    UiD ( object-id )
    SectionIdx ( shape-index )
    Elevation ( value )
    JNodePosn ( tile-x tile-z x y z )
    FileName ( shape-file.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The order shown is representative rather than mandatory for structured text.

Despite its name, `SectionIdx` in a `TrackObj` selects a **track shape**, not one `TrackSection` geometry record. The shape's `SectionIdx` path records in global `tsection.dat` then identify the ordered geometry sections through that shape. The `FileName` should agree with the selected `TrackShape`, but both values exist in observed records and should be checked independently.

`JNodePosn` contains tile X, tile Z, and local X, Y, Z. It associates junction-related positions with the placed shape. More than one `JNodePosn` can occur. TSRE5 retains a list, while the current FTS `TrackObject` model retains only the last parsed location; preservation tooling should retain all occurrences until their ordering and switch-path semantics are fully established.

## Dynamic track objects

`Dyntrack` embeds five section slots and resolves their stable IDs through the route-root `tsection.dat`:

```text
Dyntrack (
    UiD ( object-id )
    TrackSections (
        TrackSection ( SectionCurve ( curved-flag ) section-id parameter-1 parameter-2 )
        TrackSection ( SectionCurve ( curved-flag ) section-id parameter-1 parameter-2 )
        TrackSection ( SectionCurve ( curved-flag ) section-id parameter-1 parameter-2 )
        TrackSection ( SectionCurve ( curved-flag ) section-id parameter-1 parameter-2 )
        TrackSection ( SectionCurve ( curved-flag ) section-id parameter-1 parameter-2 )
    )
    SectionIdx ( dynamic-shape-index )
    Elevation ( value )
    JNodePosn ( tile-x tile-z x y z )
    CollideFlags ( flags )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The inline geometry fields have the same meaning as the route dynamic-track grammar:

- `curved-flag = 0`: `parameter-1` is straight length in metres and `parameter-2` is zero;
- nonzero `curved-flag`: `parameter-1` is arc angle in radians and `parameter-2` is radius in metres.

`SectionIdx` selects the route `TrackPath` that orders the non-empty inline section IDs. It is therefore a dynamic shape/path index, while each inline `section-id` identifies one route-specific geometry definition. All five slots should be preserved, including empty or sentinel forms whose exact editor rules are not yet documented.

These are separate index domains from global `TrackObj.SectionIdx` shape references. When changing a route's track-section index space, audit each `Dyntrack` path index and inline geometry ID against the route-root `tsection.dat`, and audit the corresponding TDB vector-section references as well. TSRE5's pinned ID-repair path remaps world dynamic-track path IDs and non-sentinel section IDs separately; see [[cross-file migration evidence|MSTS-Track-Sections#cross-file-migration-evidence]]. This describes an editor implementation, not an original MSTS migration rule.

#### Local packed-world comparison

A read-only scan of all 1,651 compressed `.w` files in one local `PRR_EAST_REG-2` route copy parsed 484,004 top-level records and identified 1,038 binary `Dyntrack` records. Each contained one direct `SectionIdx` field; the records referenced 1,036 distinct paths. None referenced paths 41175, 41254, or 41255, the three paths whose route `tsection.dat` records contain nine section IDs absent from that file. These paths were also absent from the sampled TDB vector-section shape values. The result concerns these serialized fields in this route copy only; it does not establish that the paths are invalid, unused by all tools, or rejected by MSTS. The source register records the tile identity, token-mapping basis, scan scope, and provenance limits.

## Signal objects

A world `Signal` places one signal shape and links its enabled heads to `SignalItem` records in the [[track database|MSTS-Track-Database]]. See [[signals and signal scripting|MSTS-Signals-and-Scripting]] for the `sigcfg.dat`, shape-subobject, aspect, and logic layers:

```text
Signal (
    UiD ( object-id )
    FileName ( signal-shape.s )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
    SignalSubObj ( enabled-subobject-flags )
    SignalUnits ( head-count
        SignalUnit ( subobject-index
            TrItemId ( database-id item-id )
        )
    )
)
```

`FileName` identifies a signal shape declared by route signal configuration. `SignalSubObj` is a bit mask: bit $n$ enables shape subobject $n$. Enabled subobjects can include signal heads and non-head parts such as number or gradient plates.

`SignalUnits` is not simply a second copy of all enabled bits. It contains one `SignalUnit` for each enabled **signal-head** subobject:

| Field | Meaning |
| --- | --- |
| `head-count` | Number of following `SignalUnit` blocks. |
| `subobject-index` | Index of the head in the signal shape's subobject table. |
| `database-id` | Database selector; 0 selects the rail TDB and 1 selects the road database in TSRE5's generalized handling. Ordinary rail signals are expected to use 0. |
| `item-id` | Zero-based `TrItemTable` index in the selected database. For database 0 it must identify a `SignalItem`. |

One physical multi-head mast is therefore represented by one world `Signal`, but normally has one linked TDB `SignalItem` per enabled head. Enabled decorative subobjects do not receive `SignalUnit` records; instead, TSRE5's authoring logic reflects compatible plate and user subobjects in the signal flags of the head on the same face.

The signal shape and route `sigcfg.dat` provide the subtype contract. For each unit, the selected subobject must exist, must be a signal head, and its configured signal subtype must match the linked `SignalItem` subtype. The linked item must also belong to a vector node, and its track position and facing should agree with the placed shape after coordinate conversion.

Preservation tooling should not assume a fixed maximum from the serialized grammar merely because TSRE5 stores 32 subobject slots. It should retain the count, indices, mask, and unknown records as written, then report implementation limits separately.

## Speedpost objects

A world `Speedpost` places the visible shape and carries the rendering data for its digits. It links that object to one or more [[TDB `SpeedPostItem` records|MSTS-Track-Database]]:

```text
Speedpost (
    UiD ( object-id )
    Speed_Digit_Tex ( digit-texture.ace )
    Speed_Sign_Shape ( face-count
        face-x face-y face-z face-rotation
        ...
    )
    Speed_Text_Size ( glyph-size step-x step-y )
    TrItemId ( database-id item-id )
    ...
    FileName ( sign-shape.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The common world-object records can vary in order and some producers may omit optional common fields. The speedpost-specific records have these roles:

| Record or field | Meaning and evidence |
| --- | --- |
| `Speed_Digit_Tex` | ACE texture containing the glyphs drawn on the sign. |
| `Speed_Sign_Shape` count | Number of following sign-face tuples. |
| Sign-face tuple | Local X, Y, Z position on the shape plus rotation for one text face. FTS and TSRE5 read four values per face. |
| `Speed_Text_Size` | Glyph size followed by horizontal and vertical step/offset values used when placing successive characters. |
| `TrItemId` | Repeatable database selector and zero-based item ID. Ordinary rail speedposts select database 0 and identify `SpeedPostItem` records. |
| `FileName` | Placed `.s` shape containing the physical sign or milepost model. |

FTS uses each sign-face rotation directly as an angle when constructing digit geometry. TSRE5 converts the corresponding authoring angle from degrees in `speedpost.dat` to radians before placing it in the world object, supporting radians as the world-record interpretation. Preserve the serialized value independently of any runtime coordinate conversion.

The `face-count` is not the number of linked tracks. A sign shape can contain several text faces, while repeated `TrItemId` records let one placed object apply to several nearby tracks. FTS renders the configured face set for each linked rail item. Preservation and validation code must therefore retain both cardinalities and must not require them to be equal.

TSRE5 can expand a world speedpost across tracks intersected by a line through the placed sign. It creates another TDB item for each selected track and appends another `TrItemId ( 0 item-id )` record. This is useful evidence for the repeated-link model, but the editor's search distance and creation defaults are not MSTS format requirements.

For one world speedpost, validate:

1. At least one rail link exists unless observed content establishes an intentional unlinked object.
2. Every database-0 item ID exists, has type `SpeedPostItem`, belongs to an owning vector node, and resolves near the placed object.
3. All linked rail items have the same low-two-bit subtype: milepost, warning, speed-limit sign, or resume. TSRE5 treats a mismatch as a TDB/world synchronization error.
4. Speed, displayed number, unit, train-class flags, and angle agree across links when they are intended to represent one sign. TSRE5 editing propagates these values, but preservation tooling should diagnose disagreement rather than overwrite it.
5. `Speed_Sign_Shape` contains exactly four values per declared face, and `Speed_Text_Size` contains three values.
6. The shape, digit texture, and each referenced TDB item are retained even when rendering data or flag combinations are unsupported.

### Relationship to `speedpost.dat`

Route [[`speedpost.dat`|MSTS-Speedpost-Configuration]] is an authoring catalogue, not the per-location operational state. A `Speedpost_Set` can provide separate shape families for speed-limit, warning, resume, and milepost objects, together with speed and milepost digit textures and text sizes. TSRE5 selects one family when creating an object and copies the chosen shape name, face tuples, texture, and text-size values into the world `Speedpost` record.

Consequently, the world record remains self-describing for placement and digit rendering even if the catalogue later changes. Tools should not replace the embedded values merely because the current `speedpost.dat` entry differs.

## Level-crossing objects

A world `LevelCr` places the visible crossing shape, stores its warning and animation parameters, and links it to `LevelCrItem` records in both the rail TDB and road RDB:

```text
LevelCr (
    UiD ( object-id )
    LevelCrParameters ( warning-time minimum-distance )
    CrashProbability ( value )
    LevelCrData ( flags intersection-count )
    LevelCrTiming ( initial-warning serious-warning animation-time )
    TrItemId ( database-id item-id )
    ...
    FileName ( crossing-shape.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The field names below reflect implementation terminology, not a recovered original MSTS specification:

| Record or field | Meaning and evidence |
| --- | --- |
| `LevelCrParameters` first value | FTS/Open Rails call this warning time; TSRE5 exposes it as the activation sensitivity. The disagreement means the exact MSTS trigger rule and unit remain unresolved. |
| `LevelCrParameters` second value | Minimum distance in both implementation lineages; TSRE5 exposes it as a sensitivity setting. Its precise geometric reference point remains unresolved. |
| `CrashProbability` | Numeric crash-probability setting. FTS/Open Rails parse an integer while TSRE5 stores a float and writes its numeric value. Preserve the original numeric token because accepted MSTS type, scale, and runtime use are not yet established. |
| `LevelCrData` first value | Hexadecimal flags. Implementations treat bit 0 (`0x1`) as invisible when set. They treat bits 1 and 2 together (`0x6`) as a silent-crossing convention; FTS also treats an invisible crossing as silent at runtime. Preserve all bits independently. |
| `LevelCrData` second value | TSRE5 treats this as the number of rail-road intersections and allocates room for twice that many `TrItemId` records. FTS/Open Rails retain the value but do not use it to control link parsing. Its original name and required relationship to the repeated links remain unverified. |
| `LevelCrTiming` | Three values called initial warning, serious warning, and animation time/length by both lineages. Their exact units and state-machine semantics still need primary or experimental confirmation. |
| `TrItemId` | Repeatable `(database-id, item-id)` pair. Selector 0 identifies a zero-based `LevelCrItem` in the rail TDB; selector 1 identifies one in the road RDB. |
| `FileName` | Placed crossing shape. Its animation hierarchy must be compatible with the configured timing for a moving gate or barrier, but that shape contract is outside this slice. |

The repeated links are operational data, not part of the world transform. A crossing can cover several nearby rail-road intersections, so no fixed serialized link count should be imposed. TSRE5's creation path detects intersections, creates one TDB and one RDB item for each, sets the second `LevelCrData` value to the intersection count, then serializes all rail links followed by all road links. Preservation tooling should recognize that convention without rewriting other orders or unmatched lists.

FTS/Open Rails derive `visible = (flags & 0x1) == 0` and `silent = !visible || (flags & 0x6) == 0x6`. TSRE5 labels the latter combination a silent MSTS workaround. These are implementation interpretations. They do not establish names for bits 1 and 2 separately, nor do they justify clearing either bit or discarding the second serialized `LevelCrData` value.

Two locally preserved Route Editor notes add authoring context, but not a field-level specification. *How to Place and Modify Level Crossings* describes placing the crossing at a road/track overlap, one track-item marker per track lane, stopping road traffic on the placed road lane, and placing another crossing on the opposite side to stop traffic approaching from the other direction. It also says an invisible crossing can continue to function as a traffic stop. *How to Create a Level Crossing* describes animated gate pivots and the names `GATE1` through `GATE4`; it says the crossing animates in the game but not in the editor. These instructions support the object’s editor/operational role, but do not resolve whether the notes' "lane" maps one-to-one to TSRE5's detected rail-road intersection pairs or define timing, flag-bit, or `CrashProbability` semantics. See [[level-crossing authoring evidence|MSTS-Research-Sources#level-crossing-authoring-evidence]].

In the examined TSRE5 editor revision, a newly constructed object initializes `LevelCrParameters` to `(30, 20)`, `CrashProbability` to `0`, the first `LevelCrData` value to `0`, and `LevelCrTiming` to `(60, 60, 4)`. These are editor-construction defaults only; they do not establish original MSTS defaults, units, or accepted ranges. The constructor does not establish a default for the second `LevelCrData` value.

For each world level crossing, validate:

1. Every repeated link is retained in source order and resolves through its own database selector.
2. Each selected item exists, has type `LevelCrItem`, belongs to one vector node in that database, and resolves near the placed crossing.
3. Selector 0 is used for rail items and selector 1 for road items; unknown selector values are preserved and diagnosed rather than coerced.
4. The declared intersection count is compared with the rail and road link counts. Report disagreement without truncating links or synthesizing missing items.
5. Candidate rail/road pairs form geometric intersections. Use TSRE5's grouped ordering only as an implementation convention, not the sole pairing proof.
6. All `LevelCrData` bits, timing values, and the original `CrashProbability` token survive round trips even when their semantics are unsupported.

## Platform and siding objects

A world `Platform` or `Siding` binds one placed marker to the two TDB endpoint records that define its track extent:

```text
Platform (
    UiD ( object-id )
    PlatformData ( object-flags )
    TrItemId ( database-id endpoint-a-id )
    TrItemId ( database-id endpoint-b-id )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)

Siding (
    UiD ( object-id )
    SidingData ( object-flags )
    TrItemId ( database-id endpoint-a-id )
    TrItemId ( database-id endpoint-b-id )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The two repeated `TrItemId` records are the operational identity of the extent. For ordinary rail platforms and sidings both `database-id` values are 0, and both item IDs select records of the matching type in the route TDB. Each selected endpoint's `PlatformTrItemData` or `SidingTrItemData` must point to the other selected ID.

`PlatformData` and `SidingData` are hexadecimal object flags. TSRE5 applies the same storage to both object types and interprets bit 1 (`0x2`) as the left side and bit 2 (`0x4`) as the right side of the track span. The complete original MSTS bit layout is not established, so other bits must be preserved. The disabled state used by TSRE5 is instead bit 0 of each linked TDB endpoint's type-specific flags.

The world transform places the marker object, but the two TDB items locate the actual endpoints on the rail network. Editing an endpoint in TSRE5 changes that TDB item's section distance and redundant world location; it does not derive the endpoint from the world object's `Position`. A validator should therefore treat the TDB pair as the span geometry and use the world transform as a separate placement-consistency check.

For each world platform or siding, validate:

1. Exactly two `TrItemId` records are present and both select the rail TDB.
2. Both item IDs exist, are distinct, and have the type required by the world object.
3. The selected endpoint records link reciprocally to one another.
4. Each endpoint belongs to one vector node and resolves to a valid track position.
5. The world object is the reciprocal owner of both items and does not mix endpoints from another pair.

FTS shares one `StationObject` parser for the repeated links; its current model exposes `PlatformData` for platforms but not `SidingData`. TSRE5 independently parses and writes both records. This is an implementation coverage difference, not evidence that `SidingData` is absent from the MSTS schema.

## Pickups, hazards, and sound regions

These world objects own point items in the rail TDB. Their visible transform and their linked track position are separate and should be validated independently.

### Pickup objects

See [[pickup authoring and configuration|MSTS-Pickup-Configuration]] for shape hierarchy, catalog selectors, and the distinction between configured capacity and current content.

```text
Pickup (
    UiD ( object-id )
    SpeedRange ( minimum-speed maximum-speed )
    PickupType ( type-id option-value )
    PickupAnimData ( animation-option animation-rate )
    PickupCapacity ( capacity feed-rate )
    TrItemId ( database-id item-id )
    CollideFlags ( flags )
    FileName ( shape-file.s )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

FTS/Open Rails and TSRE5 agree that the four pickup-specific records contain two numeric values each. Their names and implementation interpretations are:

| Record | Implementation-supported interpretation |
| --- | --- |
| `SpeedRange` | Minimum and maximum train speed accepted by the pickup. Open Rails interprets the serialized values as metres per second. |
| `PickupType` | Pickup category followed by an option value. TSRE5 treats the second value 1 as infinite supply; Open Rails discards it as unresolved. Preserve both values. |
| `PickupAnimData` | Animation option and animation rate or duration. The implementations differ in naming, so retain the raw pair. |
| `PickupCapacity` | Configured capacity and feed rate. Open Rails converts both serialized values from pounds to internal kilograms and kilograms per second; TSRE5 exposes the raw values as capacity and fill rate. Original MSTS units still need primary or experimental confirmation. |
| `TrItemId` | Normally one `(0, item-id)` pair selecting a TDB `PickupItem`. Open Rails stores this as a list, while TSRE5's ordinary authoring path writes one link. Preserve every occurrence. |

Current quantity is not stored in `PickupCapacity`; TSRE5 reads and edits it through the linked TDB item's `PickupTrItemData` first value. A validator should compare capacity and current quantity only as distinct states, not force them equal.

### Hazard objects

The resource chain and animation definition are documented in [[hazard configuration|MSTS-Hazard-Configuration]].

```text
Hazard (
    UiD ( object-id )
    TrItemId ( database-id item-id )
    FileName ( hazard-definition.haz )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

An ordinary hazard has no subtype-specific world payload beyond its definition filename, transform, and one rail link. The definition supplies the animated shape and behavior; its own `FileName` has a different target type. TSRE5 attempts to load the placed filename directly as a shape, an implementation disagreement that must not erase this indirection. The link normally selects database 0 and a TDB `HazzardItem`; note the spelling difference between the world and TDB tokens. TSRE5 validates the selected type, while the Open Rails parser reads but discards the database selector. Preservation tools must retain both link values.

### Sound-region objects

```text
Soundregion (
    SoundregionRoty ( rotation )
    SoundregionTrackType ( track-type )
    TrItemId ( database-id item-id )
    TrItemId ( database-id item-id )
    UiD ( object-id )
    FileName ( shape-file.s )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The second `TrItemId` illustrates repetition rather than a required count. TSRE5 parses and writes both sound-region-specific scalar records and any number of links. It uses `SoundregionTrackType` to select the track-sound category and requires it to match the second value of every linked TDB item's `TrItemSRData`. It mirrors `SoundregionRoty` into each linked item's third value and rotates the world quaternion consistently when flipping the region.

The current FTS/Open Rails world parsers examined in this slice do not model `Soundregion`, although their TDB parser recognizes `SoundRegionItem`. TSRE5 is therefore the only implementation lineage currently supporting the complete cross-file contract here. Treat its behavior as independent implementation evidence, not as proof of fixed MSTS defaults, link count, or angular range.

TSRE5's editor initializes a new sound region with a single selected TDB item, then its expansion action searches along a rotated 60-unit segment (30 units to either side of the placed object) for additional track intersections. It skips a returned intersection closer than 0.5 units and skips additional positions on the initially selected vector node. These are parameters of that editor workflow, not serialized range fields or verified MSTS placement tolerances. Do not use them to reject or normalize other sound-region link sets.

For these object types, validate:

1. Every link retains its database selector and resolves to the expected item type.
2. Pickup and hazard links normally select the rail TDB; unexpected selectors are diagnosed without rewriting them.
3. A pickup's world configuration remains distinct from its linked item's current-content value and unresolved flags.
4. Every linked sound-region item agrees with the world track type; rotations are compared modulo a full turn while raw values are preserved.
5. Missing, duplicate, or multiply owned items are reported without deleting either the world object or TDB record.

## Road car-spawner objects

A world `CarSpawner` defines an ordered road interval over which traffic is generated. Its two track-item links select the endpoint records in the road database, while route `carspawn.dat` supplies the available vehicle shapes and their lengths.

```text
CarSpawner (
    UiD ( object-id )
    CarFrequency ( interval )
    CarAvSpeed ( speed )
    TrItemId ( 1 start-item-id )
    TrItemId ( 1 end-item-id )
    StaticFlags ( flags )
    Position ( x y z )
    QDirection ( x y z w )
    VDbId ( id )
)
```

The common object records can vary in order. The examined TSRE5 authoring path writes exactly two `TrItemId` records in endpoint order, and both independent TSRE5 and derived FTS/Open Rails code resolve selector 1 through the RDB. FTS consumes the first two road links as start and destination and follows the connected road graph between them. Preserve more or fewer links if encountered, but diagnose that variant rather than truncating it to the runtime's two-link view.

FTS/Open Rails and TSRE5 initialize missing `CarFrequency` and `CarAvSpeed` values to 5 and 20 respectively. Their runtimes interpret `CarFrequency` as a mean spawning interval in seconds and `CarAvSpeed` as metres per second, then randomize each event or vehicle around the supplied value. These defaults, units, and random distributions are implementation behavior; primary MSTS documentation or controlled MSTS tests have not yet confirmed them.

### Relationship to `carspawn.dat`

The route-root [[`carspawn.dat`|MSTS-Car-Spawner-Configuration]] supplies the default ordered traffic list. Its examined grammar is a leading declared item count followed by repeated `CarSpawnerItem ( shape-file.s vehicle-length )` records. FTS/Open Rails parse the second value with distance units and use it as the vehicle length when placing front and rear positions and spacing cars. TSRE5 also reads the pair as shape name plus numeric value. The source token, numeric form, declared count, record order, and any unrecognized children should be retained. Missing shape files and count mismatches are validation issues, not reasons to renumber or collapse the list.

Both lineages also recognize `IgnoreXRotation` in a traffic list and use it to keep selected models level on road gradients. Its status in original MSTS content is not yet established, so preserve it without claiming it as a required base field.

Open Rails adds named traffic lists in `OpenRails/carspawn.dat`. Each `CarSpawnerList` can carry `ListName`, and a world object selects one with `ORTSListName`. A missing or unknown name falls back to list index 0 in the examined runtime. The overlay file, named-list wrapper, `ListName`, `ORTSListName`, and fallback are Open Rails behavior, not original MSTS schema or defaults. They should remain a separate extension layer even when stored alongside the base object model.

For each world car spawner, validate:

1. Retain all `TrItemId` records in source order and resolve each through its own database selector.
2. Require the normal first two links to select distinct RDB `CarSpawnerItem` records owned by road vector nodes.
3. Verify that the road graph connects the ordered endpoints; do not replace graph traversal with a simple difference of section distances.
4. Keep `CarFrequency` and `CarAvSpeed` as raw numeric values and report unsupported or implausible values separately from unit conversion.
5. Resolve every base-list shape and preserve its length value, list order, declared count, and optional `IgnoreXRotation` record.
6. Treat `ORTSListName` and `OpenRails/carspawn.dat` as extensions. Preserve unknown names and do not rewrite the base route list to match runtime fallback.

## TDB and world consistency

The TDB is the operational network; world files are the placed-object representation. A train can still follow TDB geometry when its visible world object is absent, which demonstrates that neither file is a complete substitute for the other.

For a TDB `TrVectorSection`, validate:

1. Its world tile identifies an existing `w<signed-X><signed-Z>.w` file.
2. Its world UID resolves to an object with the same `UiD` in that file.
3. Its shape index agrees with the object's `SectionIdx`.
4. Its geometry section index belongs to a path of that shape or dynamic `TrackPath`.
5. Its stored tile/local start and direction agree geometrically with the placed object after coordinate normalization and shape-path offsets.

The relationship is not necessarily one TDB vector section to one world object. A compound `TrackShape` can contribute several geometry sections, so multiple consecutive `TrVectorSection` records can legitimately reference the same world tile, UID, and shape index.

#### Local SCE corpus audit

A read-only structural audit of one local SCE route copy found 114 `.w` tile files, all with filenames matching the signed-coordinate pattern, and 4,514 TDB vector-section records. A later field-offset check confirmed the first two values of each fixed-width section record are the geometry-section ID and shape ID; the following values include world tile X/Z and world UID. For one independently readable text tile, `w-006111+015146.w`, all 109 TDB vector-section records resolve by tile/UID to a world `TrackObj`, and all 109 shape IDs agree with `TrackObj.SectionIdx`.

An earlier whole-route scan reported 416 records (233 distinct tile/UID keys) without a matching `TrackObj`, and 63 records with different explicit world and location tile coordinates. Those aggregate counts have not been reproduced with the corrected field mapping and a complete decoder for the route's packed world files; the prior claim that all resolved shape IDs agreed is withdrawn. Treat the counts as provisional leads, not established mismatches or proof of an MSTS tolerance violation. The original scan searched for `TrackObj` records only and did not classify alternate world object types or compare transformed geometry and path offsets.

The same route copy has one within-tile cross-type UID collision: `TrackObj` and `Static` both use UID 413 in the same world file. They have different placements and shape names. Preserve both records and report the ambiguous generic key; do not infer that their IDs are interchangeable or silently renumber either one. The route copy's producer and modification history are not authenticated. Sample hashes and the audit scope are recorded in the [[research source register|MSTS-Research-Sources#world-file-corpus-evidence]].

For a TDB junction or end-node `UiD`, validate its world tile and world-object ID against the target object. Junction rendering in FTS matches a junction node to `TrackObj` by tile and UID. `JNodePosn`, TDB location fields, and the object's placement offer additional geometric checks, but exact MSTS tolerance and repair behavior still need controlled experiments.

For world objects carrying `TrItemId` records, validate both values: the first selects the rail or road database and the second identifies the item in that database. Different object subtypes expect different numbers and kinds of linked items, so those rules belong to their subtype schemas.

TDB `CrossoverItem` records are an explicit exception to the usual interactive-object relationship. The examined implementation and community evidence represents a crossover as a reciprocal TDB item pair whose geometry selects a `TrackShape` in `tsection.dat`; it does not assign either item to a world object. A world `TrItemId` link to a crossover should therefore be diagnosed and preserved for inspection, not treated as proof of a missing crossover world-object schema.

## Open Rails world overlays

Open Rails can read a same-named file under `WORLD/OpenRails` after the base world file. The extension matches an object by `UiD`, verifies a compatible object type, and applies the supplied child records to that object. This UID-based modification mechanism is an Open Rails extension, not original MSTS world-file behavior.

Because Route Editor operations can change UIDs, an overlay can become stale even when its syntax remains valid. Overlay validation must therefore check both UID existence and object type against the current base file.

## Validation checklist

- Validate the filename as `w` plus two signed six-digit tile coordinates plus `.w`.
- Verify the root record is `Tr_Worldfile` after decoding the Kuju envelope.
- Audit `UiD` collisions within each tile across object types; retain the object token, diagnose ambiguity, and do not silently renumber or merge records.
- Retain object order, repeated records, unknown blocks, watermarks, and view-database metadata for round trips.
- Require `Position` plus either `QDirection` or `Matrix3x3` for placed objects that need a transform.
- Compare positions only after tile normalization and coordinate-system conversion.
- Resolve `TrackObj.SectionIdx` through global track shapes and `Dyntrack.SectionIdx` through route dynamic paths.
- Verify all five dynamic-track section slots and their route `tsection.dat` definitions.
- Apply the TDB/world checks above without assuming a one-to-one vector-section/object relationship.
- Validate every `TrItemId` against the selected rail or road database.
- Report world links to TDB `CrossoverItem` records as unexpected without deleting or retyping either record.
- Require all rail items linked from one world speedpost to be `SpeedPostItem` records with one subtype.
- Resolve every level-crossing link through its selected TDB or RDB and require a `LevelCrItem`, while preserving count and pairing disagreements.
- Require platform and siding world objects to carry two matching, reciprocal TDB endpoint links.
- Resolve pickup and hazard links to their matching rail item types, retaining pickup configuration and TDB current-content data separately.
- Preserve repeated sound-region links and compare their track type and rotation with the world object.
- Resolve a car spawner's first two ordered selector-1 links to RDB `CarSpawnerItem` endpoints and verify a connected road route between them.
- Preserve the top-level token for `Static`, `CollideObject`, and `Gantry`; retain collision records even when the active runtime ignores them. Treat `CollideFlags` edits reported in community discussions as unresolved unless reproduced.
- Resolve shape-backed scenery `FileName` values as shapes, but resolve `Forest.TreeTexture` and `Transfer.FileName` as route textures.
- Require forest pair records to retain exactly two values and diagnose invalid population, scale, or dimensions without replacing their raw values.
- Retain textureless forests, missing transfer dimensions, explicit zeroes, and repeated or unknown subtype records without applying editor defaults.
- Treat Open Rails overlays as a separate layer and reject UID/type mismatches.

## Implementation evidence

| Concern | Independent or derived evidence |
| --- | --- |
| Filename and tile coordinates | FTS [`TileHelper.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Common/Position/TileHelper.cs) and [`Tile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Common/Position/Tile.cs); TSRE5 [`Tile.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Tile.cpp) and [`Route.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Route.cpp) |
| Envelope and root loading | FTS [`WorldFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/WorldFile.cs); TSRE5 [`Tile.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Tile.cpp) |
| Shared fields and object dispatch | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs); TSRE5 [`WorldObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/WorldObj.cpp) |
| Static, collision, and gantry objects | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs); TSRE5 [`StaticObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/StaticObj.cpp) and [`WorldObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/WorldObj.cpp) |
| Forest objects | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs) and [`Forest.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Forest.cs); TSRE5 [`ForestObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ForestObj.cpp) |
| Transfer objects | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs) and [`Transfers.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Transfers.cs); TSRE5 [`TransferObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TransferObj.cpp) |
| Static track | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs); TSRE5 [`TrackObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TrackObj.cpp) |
| Dynamic track | FTS [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs) and [`Track.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Track.cs); TSRE5 [`DynTrackObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/DynTrackObj.cpp) |
| Speedposts | FTS [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs), [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs), and [`DynamicShapes.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Shapes/DynamicShapes.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`SpeedpostObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SpeedpostObj.cpp), [`SpeedPost.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SpeedPost.cpp), and [`SpeedPostDAT.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SpeedPostDAT.cpp) |
| Level crossings | FTS [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs) and [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`LevelCrObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/LevelCrObj.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TDB.cpp) |
| Platforms and sidings | FTS [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs) and [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`PlatformObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/PlatformObj.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TDB.cpp) |
| Pickups and hazards | FTS [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs) and Open Rails [`WorldFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/WorldFile.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`PickupObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/PickupObj.cpp), [`HazardObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/HazardObj.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TDB.cpp) |
| Sound regions | FTS [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`SoundRegionObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SoundRegionObj.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TDB.cpp) |
| Road car spawners | FTS [`RoadTrack.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/RoadTrack.cs), [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs), [`CarSpawner.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/CarSpawner.cs), and [`RoadCarSpawner.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/World/RoadCarSpawner.cs); TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), [`CarSpawnerObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/CarSpawnerObj.cpp), and [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TDB.cpp) |
| TDB/world worked examples | Stephen Dearne, [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf#page=4), pages 4-8 |

FTS retains Open Rails parser ancestry, so those projects are one derived implementation lineage. TSRE5 is used as independent implementation evidence. Their agreement supports field layouts and coordinate conversion; it does not establish all MSTS validation tolerances.

## Open questions

- Establish the original allocation and reuse rules for world-object `UiD` values and the exact behavior of duplicate IDs.
- Define all `StaticFlags`, `CollideFlags`, `VDbId`, `ViewDbSphere`, and `Tr_Watermark` semantics from primary or experimental evidence.
- Confirm `CollideFunction` values and the distinct MSTS runtime/editor semantics of `Static`, `CollideObject`, and `Gantry`.
- Confirm forest scale, area and tree-size units, textureless-forest semantics, missing-field behavior, and producer defaults against original content or controlled MSTS tests.
- Confirm transfer dimensions, texture lookup, omitted-field behavior, and original editor defaults against original content or controlled MSTS tests.
- Determine the ordering and meaning of repeated `JNodePosn` records for every junction shape.
- Measure positional and angular tolerances used by MSTS and Route Editor when reconciling TDB and world records.
- Document empty dynamic-track section slots and Route Editor repair/rebuild behavior.
- Complete pickup, sound-region, speedpost, signal, level-crossing, platform/siding, car-spawner, scenery, forest, and transfer semantics from original evidence.
- Document `.ws` world-sound files separately.

## Sources

- Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.pdf), especially pages 4-8 and 27-31: worked TDB/world relationships and dynamic track. See the [[source register|MSTS-Research-Sources]] for identity and limitations.
- Jim Ward, [Explaining MSTS' Route Folder Structure](https://trainsimulator.org/steam4me/tutorials/rt_fold.html), 22 April 2002, preserved copy updated 19 April 2010: operational distinction between terrain, placed world objects, TDB, and route `tsection.dat`.
- Steam4me, [Creating Forests in MSTS Route Editor](https://trainsimulator.org/steam4me/tutorials/forests.html), community authoring tutorial, accessed 25 October 2026: `FORESTS.DAT` editor workflow, world-file placement, billboard textures, and seasonal texture directories. It is not a complete world-file schema or evidence for the meaning of omitted `TreeTexture`.
- Elvas Tower forum thread, [“CollideFlags explanation”](https://www.elvastower.com/forums/index.php?/topic/29504-collideflags-explanation/), posts dated 6 and 8 December 2016: participants report Route Editor save/conversion changes to collision flags but explicitly leave their meaning unexplained. Do not treat the reports as a reproducible bit specification.
- *How to Convert Files to Binary Format*, preserved Train Simulator authoring note: editable Unicode world files and `ffeditc` binary conversion. See the [[source register|MSTS-Research-Sources]] for preservation status and provenance limits.
- TSRE5 and FTS source files linked in the implementation table above.

See [[MSTS content|MSTS-Content]] for the documentation roadmap.