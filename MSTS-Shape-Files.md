# Shape files (`.s` and `.sd`)

MSTS shape assets consist of a geometry file (`.s`) and an optional shape descriptor (`.sd`). Shape files contain the model, materials, transformations, level-of-detail hierarchy, and optional animation data. Shape descriptors contain smaller metadata used by editors and runtimes for detail, snapping, texture variants, bounds, obstruction, and sound behavior.

Shapes normally reside in `GLOBAL/SHAPES/`, a route's `SHAPES/`, or a vehicle's `TRAINSET/<vehicle-folder>/`. A descriptor conventionally has the same basename as its shape, but a shape can exist without an `.sd` file. Vehicle, world, signal, and `tsection.dat` records refer to the `.s` basename or to a shape through a higher-level index.

The `.s` grammar below is structural rather than a complete field catalog. FTS/Open Rails provide derived parser and runtime evidence; TSRE5 provides an independent shape-editor implementation, although its shape-specific source has not yet been fully compared field by field. The preserved *How to write shape data files* note supplies additional authoring evidence, but its publisher provenance remains unverified.

**On this page**

- **Structure:** [Serialization](#serialization) · [Shape geometry](#shape-geometry) · [Shape descriptors](#shape-descriptors)
- **Integration:** [References and lookup](#references-and-lookup) · [Implementation boundaries](#implementation-boundaries)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization

Shape and descriptor files use the Kuju/SIMISA serialization family, but their usual representations differ:

| File | Usual representation | Role |
| --- | --- | --- |
| `.s` | Structured binary, including compressed forms; structured text also occurs in authoring workflows | Geometry, materials, transformations, LOD, and animation. |
| `.sd` | Structured text STF; binary variants may occur | Optional descriptor metadata associated with the shape basename. |

The extension does not identify the envelope or encoding. Detect the SIMISA header and character encoding from bytes. Keep editable text and distribution binaries distinct when both are available, and preserve unknown tokens and records during conversion.

Interpret shape and descriptor option words through [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]].

## Shape geometry

A shape has a `Shape` root and a collection of indexed arrays and nested rendering structures. A simplified structural outline is:

```text
Shape (
    ShapeHeader ( ... )
    Volumes ( ... )
    ShaderNames ( ... )
    TextureFilterNames ( ... )
    Points ( ... )
    UVPoints ( ... )
    Normals ( ... )
    SortVectors ( ... )
    Colors ( ... )
    Matrices ( ... )
    ImageNames ( ... )
    Textures ( ... )
    LightMaterials ( ... )
    LightModelConfigs ( ... )
    VertexStates ( ... )
    PrimaryStates ( ... )
    LodControls (
        LodControl (
            DistanceLevelsHeader ( ... )
            DistanceLevel (
                DistanceLevelHeader ( ... )
                SubObject (
                    SubObjectHeader ( ... )
                    Vertices ( ... )
                    Primitives ( ... )
                )
            )
        )
    )
    Animations ( ... )
)
```

The arrays are referenced by indices from vertex, primitive, material, and transformation records. A preservation model must retain array order and the original index references; rebuilding arrays by value can change geometry or animation behavior.

See [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]] for the shared rules governing index domains, declared counts, source order, duplicates, hierarchy links, and unresolved references.

### Geometry groups

| Group | Working role | Evidence status |
| --- | --- | --- |
| `ShapeHeader` | Shape-level counts and flags | Parsed by implementations; flag semantics remain incomplete. |
| `Volumes` | Bounding volumes used for visibility/collision-related processing | Implementation evidence; exact MSTS use needs confirmation. |
| `Points`, `UVPoints`, `Normals`, `Colors` | Indexed vertex positions, texture coordinates, normals, and colors | Shared parser structure; units and coordinate conventions require corpus confirmation. |
| `Matrices` | Transformation hierarchy used by subobjects and animation | Implementation evidence; hierarchy root conventions need original-content confirmation. |
| `ImageNames`, `Textures`, `LightMaterials`, `LightModelConfigs` | Texture and lighting/material state | Implementation evidence; shader and render-state semantics remain producer-dependent. |
| `VertexStates`, `PrimaryStates` | Vertex and primitive state references | Parsed as indexed state collections; exact render-state mapping remains complex. |
| `LodControls` and `DistanceLevel` | Camera-distance LOD selection and visible subobjects | Runtime implementation evidence; distance units and selection edge rules remain open. |
| `SubObject`, `Vertices`, `Primitives` | Renderable geometry, indexed array references, and primitive lists | Parser evidence; culling and primitive details need a dedicated geometry study. |
| `Animations` | Optional controllers, keyframes, and animated transformations | Partial implementation evidence; complete animation grammar is outside this first pass. |

`DistanceLevel` records commonly contain a selection threshold and a hierarchy mapping for matrices. The hierarchy supports parent-child transformations; root markers and invalid indices should be preserved and diagnosed rather than silently repaired.

## Shape descriptors

A descriptor uses a `Shape` root, usually labelled with the shape basename, and contains optional editor/runtime metadata:

```text
Shape ( shape-name
    ESD_Detail_Level ( value )
    ESD_Alternative_Texture ( flags )
    ESD_No_Visual_Obstruction ( value )
    ESD_Snapable ( value )
    ESD_Bounding_Box ( min-x min-y min-z max-x max-y max-z )
    ESD_SubObj ( ... )
    ESD_OrtsSoundFileName ( sound-file )
    ESD_OrtsBellAnimationFps ( value )
    ESD_OrtsCustomAnimationFps ( value )
)
```

| Record | Working interpretation | Evidence status |
| --- | --- | --- |
| `ESD_Detail_Level` | Descriptor detail-level hint | Parsed by FTS/Open Rails; interaction with `.s` LOD selection remains unclear. |
| `ESD_Alternative_Texture` | Texture-variant selector flags | Some values are interpreted by implementations, but the complete flag map is unresolved. |
| `ESD_No_Visual_Obstruction` | Whether the shape obstructs visual line-of-sight | Implementation evidence; do not equate it automatically with physical collision. |
| `ESD_Snapable` | Editor snapping hint | Implementation/editor evidence; original Route Editor behavior needs testing. |
| `ESD_Bounding_Box` | Optional minimum and maximum coordinates | Empty blocks can represent an absent/null bound in implementations. Units and collision relationship require confirmation. |
| `ESD_SubObj` | Descriptor-level subobject metadata | Optional and producer-dependent. |
| `ESD_OrtsSoundFileName` | Open Rails sound reference extension | Open Rails/FTS extension, not original MSTS evidence. |
| `ESD_OrtsBellAnimationFps` / `ESD_OrtsCustomAnimationFps` | Open Rails animation timing extensions | Open Rails/FTS extension. |

An absent `.sd` file should not be treated as a malformed `.s` file. Runtimes and editors may synthesize default descriptor state, but that derived default must remain distinct from an explicitly serialized descriptor.

## References and lookup

Shape, descriptor, texture, sound, and owner-dependent asset references follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

```mermaid
flowchart LR
    WORLD[world Static or scenery object] -->|FileName| SHAPE[shape.s]
    REF[route .ref catalog] -->|Static, CollideObject, Pickup, or LevelCr FileName| SHAPE
    VEHICLE[engine or wagon definition] -->|shape reference| SHAPE
    TSECTION[tsection.dat TrackShape] -->|FileName| SHAPE
    SIGNAL[signal configuration] -->|shape reference| SHAPE
    SHAPE -->|same basename| SD[shape.sd]
    SHAPE -->|ImageNames / textures| ACE[texture.ace]
    SHAPE -->|sound extension or vehicle sound refs| SMS[sound-management files]
```

The usual lookup is relative to the owning content family: global track and scenery shapes use `GLOBAL/SHAPES`, route assets use the route's `SHAPES`, and rolling stock uses its trainset folder. A route [[`.ref` catalog|MSTS-Reference-Files]] may instead use `FileName` for a hazard definition or ACE texture according to its top-level type, so the field name alone does not prove a shape reference. A loader must retain the raw filename and owning context because the same basename can occur in different content roots.

A missing `.sd`, `.ace`, or referenced shape should be diagnosed while retaining the referring record. Do not infer that a descriptor's bounding box is the same thing as the `.s` volume or a vehicle's physical collision shape.

## Implementation boundaries

FTS and Open Rails share parser ancestry and form one derived implementation lineage for shape and descriptor behavior. Their loaders validate indexed arrays, hierarchy relationships, and references, and their runtime uses distance levels for LOD selection. TSRE5 independently supports shape viewing and editing, but a field-by-field comparison of its shape parser remains future work.

The preserved shape-authoring note documents `.sd` location, detail levels, alternative textures, bounding boxes, and collision-related behavior. It is useful technical evidence but cannot currently be labelled definitive Microsoft/Kuju documentation. `ESD_Orts*` records and any runtime defaults must remain separate from the original MSTS field set.

`ESD_No_Visual_Obstruction` concerns visual obstruction in the examined implementation. It must not be documented as a physical collision switch without original-content or controlled-editor evidence. Likewise, an alternative-texture flag name or one observed value does not establish the complete seasonal/night texture mapping.

## Validation checklist

- Detect the SIMISA envelope, representation, and encoding before parsing.
- Validate shape array counts and every indexed reference without reordering arrays.
- Validate matrix hierarchy parents and preserve root or sentinel values.
- Validate LOD distance levels, subobject references, primitive indices, and state references.
- Treat `.sd` as optional and preserve absent, empty, and explicit descriptor records distinctly.
- Preserve descriptor flags, optional bounds, and unknown fields without converting them to inferred booleans.
- Resolve shape, descriptor, texture, and sound references relative to the owning content root.
- Keep visual obstruction, bounding volumes, and physical collision as separate concepts until evidence proves equivalence.
- Preserve text/binary source and distribution variants separately when both are available.

## Open questions

- Complete the `.s` binary/text grammar, including exact scalar types, array counts, primitive formats, and state records.
- Confirm coordinate units, axis conventions, winding/culling rules, and `ShapeHeader` flag meanings.
- Determine LOD distance units, threshold behavior, and matrix hierarchy indexing rules.
- Catalog alternative-texture flags and their seasonal/night/runtime meanings.
- Establish the relationship among `Volumes`, `.sd` bounding boxes, visual obstruction, and physical collision.
- Complete animation controller and keyframe documentation.
- Compare TSRE5 shape parsing field by field with FTS/Open Rails.
- Confirm descriptor lookup, defaults, duplicate records, and missing-descriptor behavior in MSTS and the Route Editor.

## Sources

- FTS [`ShapeFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ShapeFile.cs), [`ShapeDescriptorFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ShapeDescriptorFile.cs), and [`Shape.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Shape.cs): derived shape and descriptor parsing/models.
- FTS runtime [`SharedShape.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/ActivityRunner/Viewer3D/Shapes/SharedShape.cs): derived LOD and distance-level behavior.
- Open Rails shape and descriptor code in the [`Orts.Formats.Msts`](https://github.com/openrails/openrails/tree/master/Source/Orts.Formats.Msts) source tree: shared derived lineage.
- TSRE5 shape viewer/editor code in the [TSRE5 repository](https://github.com/GokuMK/TSRE5): independent implementation evidence; field-by-field extraction remains open.
- *How to write shape data files*, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: preserved authoring note with unverified publisher provenance.
- [[vehicles and rolling stock|MSTS-Vehicles-Rolling-Stock]], [[world files (`.w`)|MSTS-World-Files]], and [[track section database (`tsection.dat`)|MSTS-Track-Sections]]: shape-consuming schemas.
