# Vehicles and rolling stock (`.eng`, `.wag`, `.cvf`)

MSTS rolling stock is split across reusable vehicle definition files and optional cab-view files. Engine files (`.eng`) describe powered or control vehicles, wagon files (`.wag`) describe unpowered vehicles and freight behavior, and cab-view files (`.cvf`) describe driver viewpoints, displays, and controls. Vehicle files normally reside in `TRAINS/TRAINSET/<vehicle-folder>/`; cab views are commonly placed in a `CABVIEW/` subfolder.

A consist (`.con`) selects these definitions but does not embed their full physics or cab schema. This page establishes the file-family boundaries and common references; the complete parameter-by-parameter physics grammar remains a separate research task.

**On this page**

- **File families:** [File family and serialization](#file-family-and-serialization) · [Vehicle definitions](#vehicle-definitions) · [Cab-view files](#cab-view-files)
- **Integration:** [Cross-file relationships](#cross-file-relationships) · [Implementation differences](#implementation-differences)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## File family and serialization

These files use the Kuju/SIMISA structured serialization family, with file-specific roots and token vocabularies. A simplified outline is:

```text
Engine ( Steam | Diesel | Electric | Control
    Wagon ( ...common vehicle records... )
    Engine-specific records...
)

Wagon (
    ...common vehicle records...
    Wagon-specific records...
)

Tr_CabViewFile (
    ...viewpoints, textures, and controls...
)
```

The outlines are illustrative. Detect the actual envelope and encoding from bytes, and preserve unknown records, repeated records, order, and raw numeric values. Engine and wagon files can be distributed in text or structured-binary forms; the extension does not identify the encoding by itself.

## Vehicle definitions

### Common vehicle identity and appearance

Engine and wagon definitions share a broad family of records for identity, physical dimensions, shape references, sounds, couplers, brakes, and other subsystems. Exact required fields and ordering vary by vehicle type and producer.

| Concern | Typical records or references | Evidence status |
| --- | --- | --- |
| Vehicle identity | `Wagon`, `Name`, `Description` | Common implementation and guide evidence. |
| Shape | shape-file and shape-descriptor references | Cross-file implementation evidence; exact record names vary by vehicle class. |
| Dimensions and mass | length, width, height, mass/inertia values | Parameter-guide and implementation evidence; units need field-specific confirmation. |
| Sounds | sound-management references | Implementation and vehicle-guide evidence. |
| Couplers and brakes | coupler, brake, and train-handling blocks | Vehicle-family implementation evidence. |
| Freight | `FreightAnimations` and load-related records | Wagon/editor evidence; matching and animation-state rules remain incomplete. |
| Interior | `InteriorShapeFileName` and related records | Wagon implementation evidence; original support varies. |
| Cab view | `CabView` or `CabViewFile` reference | Engine/control-vehicle relationship; file lookup rules need corpus testing. |

The old `.eng`/`.wag` reference guide in the research collection documents ordered parameters, units, comments, lights, and engine/wagon differences. Its publisher provenance is not yet verified, so use it as preserved technical/community evidence rather than unqualified official MSTS documentation.

### Engine types

The examined implementations recognize engine categories including `Steam`, `Diesel`, `Electric`, and `Control`. The category selects additional power, fuel, electrical, control, and cab-related records. Do not parse every engine as a wagon with a few extra fields: the shared records and engine-specific blocks have different validity and unit rules.

`Control` and end-of-train behavior are especially producer-dependent. Preserve the root category and all unknown blocks even when a runtime cannot instantiate the vehicle.

### Wagon-specific behavior

Wagons can reference interior shapes and freight animations, and their physical and braking parameters affect the assembled consist. A wagon definition may be used by more than one consist, so load state and activity-specific placement must not be written back into the reusable vehicle definition without explicit provenance.

## Cab-view files

A cab-view file uses a `Tr_CabViewFile` root and commonly contains:

| Group | Working interpretation |
| --- | --- |
| `Position` / `Direction` arrays | Paired viewpoint positions and orientations for cab views. Preserve index pairing. |
| `CabViewFile` | 2D cab texture or view asset reference. |
| `ViewsNight` / `ViewsLight` | Alternate view assets for lighting conditions. |
| `CabViewControls` | Collection of gauges, dials, digits, and control display definitions. |
| `CabViewCabs3D` | 3D cab-view records where supported by the producer. |

A vehicle's cab reference commonly resolves from the engine/control definition into a `.cvf` file under the vehicle folder or `CABVIEW/`. The exact relative-path, fallback, and multi-cab selection rules vary. Preserve raw references, viewpoint ordering, and unknown controls rather than collapsing them to a single camera.

## Cross-file relationships

```mermaid
flowchart LR
    ACT[activity.act] --> SRV[service.srv]
    SRV --> CON[consist.con]
    CON --> ENG[vehicle.eng]
    CON --> WAG[vehicle.wag]
    ENG --> CVF[cabview.cvf]
    ENG --> SHP[shape and descriptor files]
    WAG --> SHP
    ENG --> SMS[sound-management files]
    WAG --> SMS
```

The normal lookup chain is:

1. An activity or service selects a consist.
2. The consist selects ordered engine, wagon, and EOT definitions by folder and basename.
3. Each vehicle definition selects shapes, descriptors, sounds, and optional cab or interior files.
4. The assembled consist supplies vehicle instances, orientation, and load state to the activity/runtime.

A missing shape, sound, cab, or descriptor should be diagnosed without removing the vehicle definition or changing its serialized reference.

## Implementation differences

FTS and Open Rails share much of their format ancestry and provide derived parser/runtime evidence. TSRE5 supplies independent editor structures for consists, vehicles, and cab views. The preserved reference guide adds community/primary-era parameter descriptions, but it is not sufficient to settle every field.

Numeric storage, defaults, optional blocks, cab-view lookup, freight animation matching, and engine/control-vehicle handling vary across implementations. Open Rails extensions and runtime-only defaults must not be presented as original MSTS records.

## Validation checklist

- Detect the actual SIMISA envelope and encoding for each file.
- Validate the vehicle root and preserve the engine category or wagon root.
- Resolve consist folder/name references without rewriting the raw values.
- Preserve ordered parameter blocks, unknown fields, repeated records, and raw units.
- Check shape, descriptor, sound, cab, interior, and freight-animation references while retaining unresolved records.
- Validate paired cab `Position`/`Direction` entries and preserve their indices.
- Keep reusable vehicle definitions separate from consist orientation/load state and activity objects.
- Apply a vehicle-type profile before interpreting engine, wagon, EOT, or control-specific records.

## Open questions

- Establish complete `.eng` and `.wag` root grammars, required fields, ordering, and encoding variants.
- Catalog parameter units, defaults, ranges, and engine/wagon subtype differences from original content.
- Confirm `.cvf` viewpoint, lighting, control, and 3D-cab grammars against original cab files.
- Determine cab lookup and fallback behavior for multiple cab views and missing files.
- Establish freight-animation/load matching rules and the boundary between `.wag` definitions and `.con` load state.
- Confirm EOT and control-vehicle semantics in MSTS and the Route Editor.
- Separate original records from Open Rails extensions and runtime-generated defaults.

## Sources

- FTS [`EngineFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/EngineFile.cs), [`CabViewFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/CabViewFile.cs), and MSTS model code: derived vehicle and cab parsing.
- Open Rails format code in the [`Orts.Formats.Msts`](https://github.com/openrails/openrails/tree/master/Source/Orts.Formats.Msts) source tree: derived compatibility behavior.
- TSRE5 vehicle and cab editor structures in the [TSRE5 repository](https://github.com/GokuMK/TSRE5): independent editor evidence.
- `*.eng and .wag file reference guide`, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: preserved parameter and unit reference with unverified publisher provenance.
- [[MSTS-Consist-Files|consist files (`.con`)]] and [[MSTS-Service-Files|service files (`.srv`)]]: composition and operations contracts.
