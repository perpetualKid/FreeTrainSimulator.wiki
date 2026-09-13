# Vehicles and rolling stock (`.eng`, `.wag`, `.cvf`)

MSTS rolling stock is split across reusable vehicle definition files and optional cab-view files. Engine files (`.eng`) describe powered or control vehicles, wagon files (`.wag`) describe unpowered vehicles and freight behavior, and cab-view files (`.cvf`) describe driver viewpoints, displays, and controls. Vehicle files normally reside in `TRAINS/TRAINSET/<vehicle-folder>/`; cab views are commonly placed in a `CABVIEW/` subfolder.

A consist (`.con`) selects these definitions but does not embed their full physics or cab schema. This page establishes the file-family boundaries and common references; the complete parameter-by-parameter physics grammar remains a separate research task.

**On this page**

- **File families:** [File family and serialization](#file-family-and-serialization) · [Vehicle definitions](#vehicle-definitions) · [Common physical records](#common-physical-records) · [Brakes and couplers](#brakes-and-couplers)
- **Subsystems:** [Engine-specific records](#engine-specific-records) · [Wagon-specific records](#wagon-specific-records) · [Cab-view files](#cab-view-files)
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

The outlines are illustrative. Detect the actual envelope and encoding from bytes, and preserve unknown records, repeated records, order, and raw numeric values. Engine and wagon files can be distributed in text or structured-binary forms; the extension does not identify the encoding by itself. Use [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]] to keep source suffixes, field-specific implied units, conversions, and defaults distinct.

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

## Common physical records

The common vehicle layer describes the object that is placed in a consist. The examined implementations commonly expose the following groups:

| Group | Typical records | Working interpretation | Evidence status |
| --- | --- | --- | --- |
| Identity | `Wagon`, `Name`, `Description`, `Type` | Vehicle category and display metadata | FTS/Open Rails and TSRE5 evidence; exact required fields vary. |
| Appearance | `Shape`, `MainShape`, `InteriorShapeFileName` | Shape and optional interior references | Cross-file implementation evidence. |
| Dimensions | `Size ( width height length )` or equivalent fields | Vehicle dimensions | FTS parses these as distances, normally metres. Original units and tolerances remain unverified. |
| Mass | `Mass` | Vehicle mass | FTS/Open Rails parse mass in kilograms; preserve raw values and unit suffixes. |
| Sounds | `Sound`, inside/cab sound records | SMS references for external and internal sound | See [sound assets](MSTS-Sound-Files). |
| Lights | `Lights` | Light effects and visibility state | Implementation evidence; complete original light grammar remains open. |
| Animation | coupling, door, freight, and shape-state records | Visual state changes tied to vehicle operation or load | Producer-dependent; preserve unknown animation records. |

The root category and vehicle type must be applied before interpreting subtype records. A control trailer, tender, heating vehicle, and ordinary wagon can share physical records while having different operational roles.

## Brakes and couplers

Brake and coupling blocks are part of the assembled train's physical contract, but many values have no confirmed original MSTS units or defaults in the current evidence:

| Group | Typical records or values | Working interpretation |
| --- | --- | --- |
| Brake system | `BrakeSystemType`, `BrakeEquipmentType` | Air, vacuum, electro-pneumatic, or producer-specific equipment and options. |
| Brake force | `MaxBrakeForce`, handbrake force | Service or handbrake force values, commonly parsed as force units by FTS/Open Rails. |
| Coupler spring | `Coupling ( Spring ( Tension ... ) ( Compression ... ) )` | Slack, spring, and break behavior for the coupling connection. |
| Coupler animation | front/rear coupler and air-hose animation records | Optional shape references and animation dimensions. |
| Advanced coupling | `ORTSCompressionSlack`, rigid or extended coupling records | Open Rails extension; not original MSTS evidence. |

Coupler records can occur in more than one orientation or position. Preserve the order and distinguish omitted, zero, and explicitly rigid values. Do not reduce a coupling block to one scalar slack value during a round trip.

## Engine-specific records

An engine root conventionally contains a category such as `Steam`, `Diesel`, `Electric`, or `Control`. The category selects additional records and runtime subsystems.

| Category | Typical groups | Evidence boundary |
| --- | --- | --- |
| Steam | boiler, heating, water, cylinder and regulator-related records | FTS/Open Rails simulation evidence; complete original steam grammar and units remain open. |
| Diesel | idle/max/governor RPM, diesel transmission, gearbox, fuel tank, oil pressure, temperature, and exhaust records | FTS/Open Rails parser/runtime evidence; many records are implementation extensions or need content confirmation. |
| Electric | pantographs, circuit breaker, master key, power supply, current and voltage records | Derived implementation evidence; electrical defaults and original records require separate study. |
| Control | control-trailer gearbox, cab, power-supply, and traction cut-off records | Producer-dependent; do not treat a control vehicle as a powered engine without checking its category. |

Common power and fuel records include `MaxPower`, `MaxForce`, `MaxCurrent`, `MaxDieselLevel`, and diesel consumption values. FTS/Open Rails associate these with power, force, current, and volume units, but the original MSTS accepted ranges, default values, and unit suffix behavior are not fully established.

Records beginning with `ORTS` or nested in `ortsdieselengines`, `ortsmasterkey`, or `ortscircuitbreaker` are Open Rails extensions unless independent original-content evidence demonstrates otherwise. Preserve them in an extension layer.

## Wagon-specific records

Wagon definitions add load, interior, wheel, and specialized vehicle behavior:

| Group | Typical records | Working interpretation |
| --- | --- | --- |
| Freight animation | `FreightAnimations`, `FreightShapeFileName`, maximum animation level | Shape states for loaded or unloaded freight. Matching to consist load state remains incomplete. |
| Interior | `Inside`, `InteriorShapeFileName`, `PassengerCabinFile` | Passenger or interior shape and optional cabin data. |
| Interior sound | `InteriorSoundFileName` and nested sound references | Internal SMS selection; see [sound assets](MSTS-Sound-Files). |
| Wheels and axles | `NumWagonAxles`, wheelbase, bearing and friction records | Rolling resistance and wheel geometry; several detailed records are ORTS extensions. |
| Passenger power | scripted passenger-car power-supply records | Open Rails extension for heating and auxiliary power behavior. |
| 3D cab | `ORTS3DCab` and related shape/sound/head-position records | Open Rails extension beyond the basic cab-view contract. |

Load state belongs to a vehicle instance or consist operation, not automatically to the reusable `.wag` source. Keep freight-animation declarations separate from `.con` orientation and load records.

## Cab-view files

A cab-view file uses a `Tr_CabViewFile` root and commonly contains:

| Group | Working interpretation |
| --- | --- |
| `Position` / `Direction` arrays | Paired viewpoint positions and orientations for cab views. Preserve index pairing. |
| `CabViewFile` | 2D cab texture or view asset reference. |
| `ViewsNight` / `ViewsLight` | Alternate view assets for lighting conditions. |
| `CabViewControls` | Collection of gauges, dials, digits, and control display definitions. |
| `CabViewCabs3D` | 3D cab-view records where supported by the producer. |

Cab controls are usually represented as a counted or repeated collection below `CabViewControls`. Control records can describe speedometers, ammeters, reversers, throttles, fuel/water gauges, gears, pantographs, digits, needles, and other displays. The control type selects additional texture, position, range, and animation fields; do not parse all controls as one generic gauge.

Viewpoint `Position` and `Direction` entries are index-paired in the examined implementations. Preserve both collections and their original cardinality. Night and light-view references select alternate cab assets, commonly under `NIGHT/` or `CABLIGHT/`, but lookup and fallback rules vary by producer.

A vehicle's cab reference commonly resolves from the engine/control definition into a `.cvf` file under the vehicle folder or `CABVIEW/`. The exact relative-path, fallback, and multi-cab selection rules vary. Preserve raw references, viewpoint ordering, and unknown controls rather than collapsing them to a single camera.

## Cross-file relationships

Vehicle-folder, shape, cab, sound, texture, and variant references follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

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
- [[consist files (`.con`)|MSTS-Consist-Files]] and [[service files (`.srv`)|MSTS-Service-Files]]: composition and operations contracts.
