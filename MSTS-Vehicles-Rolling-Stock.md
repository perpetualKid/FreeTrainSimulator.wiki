# Vehicles and rolling stock (`.eng`, `.wag`, `.cvf`)

MSTS rolling stock is split across reusable vehicle definition files and optional cab-view files. Engine files (`.eng`) describe powered or control vehicles, wagon files (`.wag`) describe unpowered vehicles and freight behavior, and cab-view files (`.cvf`) describe driver viewpoints, displays, and controls. Vehicle files normally reside in `TRAINS/TRAINSET/<vehicle-folder>/`; cab views are commonly placed in a `CABVIEW/` subfolder.

A consist (`.con`) selects these definitions but does not embed their full physics or cab schema. This page covers shared structure, resource identities, physical records, couplings/brake foundations, and diesel/electric/steam propulsion cores; detailed pneumatic circuits, auxiliary systems, and the complete parameter-by-parameter grammar remain separate research increments.

**On this page**

- **File families:** [File family and serialization](#file-family-and-serialization) · [Vehicle definitions](#vehicle-definitions) · [Common physical records](#common-physical-records) · [Brakes and couplers](#brakes-and-couplers)
- **Shared vehicle schema:** [Identity and resources](#identity-and-resource-records) · [Dimensions, mass, and balance](#dimensions-mass-and-balance) · [Inertia box](#inertia-box-and-implementation-boundaries)
- **Train handling:** [Coupling springs](#legacy-coupling-and-spring-records) · [Buffers and extensions](#buffers-and-extension-boundaries) · [Brake equipment and forces](#brake-equipment-and-force-records)
- **Pneumatics:** [Pressures, rates, reservoirs](#pneumatic-pressures-rates-and-reservoirs) · [Controller ownership](#locomotive-brake-controller-boundary)
- **Subsystems:** [Engine-specific records](#engine-specific-records) · [Wagon-specific records](#wagon-specific-records) · [Cab-view files](#cab-view-files) · [CVF structure](#cvf-root-and-view-slots) · [Cab controls](#cab-view-control-collections)
- **Diesel:** [Performance and RPM](#diesel-performance-and-rpm) · [Fuel](#diesel-fuel-records) · [Transmission and gears](#diesel-transmission-and-gear-records)
- **Electric:** [Performance and supply](#electric-performance-current-and-route-supply) · [Pantographs](#pantograph-controller-and-animation-boundary) · [Power controls and extensions](#electric-power-control-and-extension-boundaries)
- **Steam:** [Boiler, fire, and water](#steam-boiler-fire-and-water-records) · [Cylinders and controls](#steam-cylinders-regulator-and-cutoff) · [Auxiliaries and operating limits](#steam-auxiliaries-and-operating-limits) · [Model boundaries](#steam-implementation-and-extension-boundaries)
- **Integration:** [Cross-file relationships](#cross-file-relationships) · [Implementation differences](#implementation-differences)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## File family and serialization

These files use the Kuju/SIMISA structured serialization family, with file-specific roots and token vocabularies. A simplified outline is:

```text
...SIMISA envelope...

Wagon ( vehicle-id
    Type ( Engine )
    WagonShape ( "vehicle.s" )
    ...common physical and resource records...
)

Engine ( engine-id
    Wagon ( vehicle-id )
    Type ( Electric )
    ...engine-specific records...
)
```

This illustrates an `.eng` file: its common `Wagon` and powered `Engine` blocks are **top-level siblings**, not a full wagon definition nested inside an engine category. The engine's small `Wagon ( vehicle-id )` associates it with the common definition; it does not duplicate the physical body. The `Engine` positional value is an identity, while `Type ( Steam | Diesel | Electric )` is a child selector. These alternatives are conceptual notation, not a literal combined token.

A `.wag` normally has the common top-level `Wagon ( vehicle-id ... )` without the powered block; its `Type` can be `Freight`, `Carriage`, or `Tender` in the recovered guide. A `.cvf` is a separate file with `Tr_CabViewFile ( ... )`, not a third block to append to the vehicle file.

The outlines are illustrative. Detect the actual envelope and encoding from bytes, and preserve unknown records, repeated records, order, and raw numeric values. Engine and wagon files can be distributed in text or structured-binary forms; the extension does not identify the encoding by itself. Use [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]] to keep source suffixes, field-specific implied units, conversions, and defaults distinct.

The two inspected community files have UTF-16LE BOMs and `SIMISA@@@@@@@@@@JINX0D0t______` text signatures. This is observed content, not an exclusive encoding rule. TSRE5 independently dispatches top-level wagon and engine blocks. The recovered guide's introduction says both file types begin with a wagon definition and presents a recommended parameter order; tolerant modern readers do not prove that every reordering is accepted by MSTS.

## Vehicle definitions

### Common vehicle identity and appearance

Engine and wagon definitions share a broad family of records for identity, physical dimensions, shape references, sounds, couplers, brakes, and other subsystems. Exact required fields and ordering vary by vehicle type and producer.

| Concern | Typical records or references | Evidence status |
| --- | --- | --- |
| Vehicle identity | `Wagon`, `Name`, `Description` | Common implementation and guide evidence. |
| Shape | `WagonShape`, plus separately resolved shape descriptor/resources | Guide and implementation evidence; a descriptor is not an invented child of `WagonShape`. |
| Dimensions and mass | length, width, height, mass/inertia values | Parameter-guide and implementation evidence; units need field-specific confirmation. |
| Sounds | sound-management references | Implementation and vehicle-guide evidence. |
| Couplers and brakes | coupler, brake, and train-handling blocks | Vehicle-family implementation evidence. |
| Freight | `FreightAnimations` and load-related records | Wagon/editor evidence; matching and animation-state rules remain incomplete. |
| Interior | `InteriorShapeFileName` and related records | Wagon implementation evidence; original support varies. |
| Cab view | Engine `CabView` | Guide and examined reader token; `CabViewFile` is an internal model/property name, not established here as an original token. |

The old `.eng`/`.wag` reference guide in the research collection documents ordered parameters, units, comments, lights, and engine/wagon differences. Its publisher provenance is not yet verified, so use it as preserved technical/community evidence rather than unqualified official MSTS documentation.

### Engine types

The examined implementations recognize engine categories including `Steam`, `Diesel`, `Electric`, and `Control`. The category selects additional power, fuel, electrical, control, and cab-related records. Do not parse every engine as a wagon with a few extra fields: the shared records and engine-specific blocks have different validity and unit rules.

`Control` and end-of-train behavior are especially producer-dependent and are not established here as original guide categories. Preserve the engine `Type` and all unknown blocks even when a runtime cannot instantiate the vehicle.

### Wagon-specific behavior

Wagons can reference interior shapes and freight animations, and their physical and braking parameters affect the assembled consist. A wagon definition may be used by more than one consist, so load state and activity-specific placement must not be written back into the reusable vehicle definition without explicit provenance.

## Common physical records

The common vehicle layer describes the object that is placed in a consist. The examined implementations commonly expose the following groups:

| Group | Typical records | Working interpretation | Evidence status |
| --- | --- | --- | --- |
| Identity | `Wagon`, `Name`, `Description`, `Type` | Vehicle category and display metadata | FTS/Open Rails and TSRE5 evidence; exact required fields vary. |
| Appearance | `WagonShape`; optional `Inside ( PassengerCabinFile ... )` | Main and passenger-interior shapes | Guide and FTS evidence; internal shape-property names must not be substituted for serialized tokens. |
| Dimensions | `Size ( width height length )` | Vehicle dimensions | Guide explicitly gives metres and order; FTS uses distance readers. |
| Mass | `Mass ( value-with-unit )` | Vehicle mass | Guide prescribes metric tonnes with `t`; FTS normalizes accepted mass units to kilograms. |
| Balance | `CentreOfGravity ( x y z )` | Offset from the vehicle object's origin | Guide gives metres; FTS reads distances but restricts longitudinal offset in its runtime model. |
| Inertia | `InertiaTensor ( Box ( width height length ) )` | Dimensions of a mass-distribution box | Guide and observed content, not a matrix payload; consumption differs among readers. |
| Sounds | `Sound`, inside/cab sound records | SMS references for external and internal sound | See [sound assets](MSTS-Sound-Files). |
| Lights | `Lights` | Light effects and visibility state | Implementation evidence; complete original light grammar remains open. |
| Animation | coupling, door, freight, and shape-state records | Visual state changes tied to vehicle operation or load | Producer-dependent; preserve unknown animation records. |

The root category and vehicle type must be applied before interpreting subtype records. A control trailer, tender, heating vehicle, and ordinary wagon can share physical records while having different operational roles.

### Identity and resource records

| Record/context | Meaning and boundary |
| --- | --- |
| `Wagon ( vehicle-id ... )` | Positional internal vehicle identity. Distinct from filename stem, translated/display `Name`, and consist-instance `UiD`. |
| `Engine ( engine-id ... )` / `Wagon ( vehicle-id )` | Powered-definition identity and associated common vehicle ID. Preserve both; exact original mismatch/multi-definition handling remains open. |
| Common `Type` versus engine `Type` | Common `Engine`/`Freight`/`Carriage`/`Tender` classification versus propulsion selector. The same token has different owners. |
| `WagonShape ( filename )` | Main `.s` resource. TSRE5 and FTS read the explicit filename; do not replace it with the vehicle ID. |
| `Sound ( filename )` | SMS reference whose owning block matters. External wagon and engine/cab sound records must not be collapsed by token name alone. |
| Engine `CabView ( filename )` | `.cvf` reference, distinct from the cab's own textures/viewpoints and any later 3D-cab extensions. |
| `Inside ( PassengerCabinFile ... )` | Passenger-interior resource layer, separate from the driver's cab. |

Resource ownership, folder/basename composition, case, implied extensions, and unresolved references follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]]. Consist selection uses filename/folder, not the internal ID or display name. Main shape, interior, cab, SMS, and textures can each have different relative lookup contexts; no universal search precedence is claimed here.

The small FTS `EngineFile` reader extracts display name, description, and `CabView`; it is not the complete vehicle parser. Physical records are consumed by simulation `MSTSWagon` and subclasses. A content browser successfully loading metadata therefore does not establish physical-field coverage or a lossless round trip.

### Dimensions, mass, and balance

The recovered *Eng and wag file reference guide*, v2-copy parameter entries **Size**, **Mass**, and **CentreOfGravity**, establishes these authoring conventions:

- `Size`: width across track, height, length along track, in metres. The guide says length excludes coupling length and should be at least the corresponding shape-descriptor bounding-box length. That is source authoring guidance, not a newly measured collision algorithm or a reason to overwrite differing source dimensions.
- `Mass`: explicitly suffixed metric tonnes (`t`, 1000 kg), not US short tons. The guide's prescription does not settle original acceptance of bare values or every alternative suffix.
- `CentreOfGravity`: X/Y/Z offset from the wagon object's origin, in metres. It is a vehicle-local offset, not a route/tile location or absolute height above sea level.

FTS reads `Size` in width/height/length order using distance units (bare values default to metres). Its `Mass` reader accepts bare/kg values as kilograms, `t` as metric tonnes, `lb`, `t-uk`, and `t-us`, then stores kilograms. These are **derived parser rules**, not a universal original MSTS suffix specification. A bare `33.5` and `33.5t` are not equivalent in that reader.

FTS reads all three centre-of-gravity components as distances, but warns and replaces Z with zero when its magnitude exceeds one metre. It also clamps parsed mass below `0.1` kg to `0.1` kg. These adjustments are implementation behavior, not original valid ranges or source values to write back. Keep raw source values, suffixes, missing-versus-explicit state, and diagnostics alongside normalized quantities.

Shape geometry, `.sd` bounds, `Size`, inertia-box dimensions, and coupler geometry are separate descriptions. They need not be identical in observed content. The public Open Rails physics manual's **Wind Resistance** discussion says its model uses width/height from `Size` by default; this illustrates a derived consumer, not proof that `Size` is solely a visual bounding box or that MSTS uses the same calculation.

### Inertia box and implementation boundaries

```text
InertiaTensor (
    Box ( width height length )
)
```

The guide's **InertiaTensor** entry describes a box for calculating mass distribution, with metre-valued width/height/length, and recommends matching `Size`. It does **not** serialize nine moment/product components or direct kg-metre-squared values in this form. Preserve the nested `Box` tag and dimensions; do not replace it with a calculated tensor.

The observed `30000` engine's `Size` and inertia box differ, whereas its companion carriage has matching dimensions. This is a documented producer/content variant, not proof of either correctness or original-runtime acceptance. No handler consuming `InertiaTensor` was located in the examined FTS rolling-stock source search; TSRE5's inspected vehicle reader also does not model it. That absence is not evidence the record is invalid or irrelevant in MSTS.

Original alternative inertia forms, requiredness, default inertia when omitted, coupling to mass/centre-of-gravity, and editor/runtime tolerance remain unresolved. No original MSTS simulation or editor experiment was performed for these claims. Source identities and the two sample hashes are in the [[vehicle physical-schema evidence register|MSTS-Research-Sources#vehicle-physical-schema-evidence]].

## Brakes and couplers

These records are children of the common top-level `Wagon` block in either `.eng` or `.wag`. The recovered guide, independent TSRE5 editor, derived FTS reader, and observed community vehicles support different portions of the schema; none alone establishes the complete original runtime.

### Legacy coupling and spring records

```text
Coupling (
    Type ( Automatic )
    CouplingUniqueType ( "example-family" )
    Spring (
        Stiffness ( first-stage second-stage )
        Damping ( first-stage second-stage )
        Break ( first-stage second-stage )
        r0 ( rest-length transition-length )
    )
    CouplingHasRigidConnection ( 1 )
)
```

This is a structural illustration, not a mandatory-field template. The guide's **Coupling** entry describes up to two `Coupling` blocks for different ends; retain their order and do not merge them into one map. Original end assignment under vehicle reversal and malformed/extra-block handling remain open.

| Record | Historical guide interpretation | Implementation/evidence boundary |
| --- | --- | --- |
| `Type` | `Bar`, `Automatic`, or `Chain`; guide describes bar connections as non-decouplable and matching types as necessary for coupling. | TSRE5 reads the type; no matching type/unique-type enforcement handler was located in the examined FTS wagon parser. Do not infer compatibility from parsing alone. |
| `CouplingUniqueType` | Optional string restricting compatibility to matching unique type and `Type`. | Guide evidence; not a numerical ID or a shape/resource filename. Preserve even if a consumer ignores it. |
| `Spring` | Two extension-dependent stages, initially softer then typically stiffer; guide says the spring acts in compression as well as extension. | **The pair is not front/rear, nor tension/compression.** Do not replace it with invented nested `Tension` / `Compression` blocks. |
| `Stiffness` | Two stage coefficients. | Guide wording says “Newton Meters,” but observed files use `N/m`, and FTS explicitly reads stiffness in N/m. Preserve this documentary unit ambiguity rather than claiming torque units or silently rewriting suffixes. |
| `Damping` | Two stage damping coefficients. | Guide's prose unit wording is ambiguous; observed files use `N/m/s`. FTS's generic resistance reader recognizes that spelling and `Ns/m`, but no legacy coupling `Damping` handler was located in its wagon parser. That generic unit support is not proof the field is simulated. |
| `Break` | Two force thresholds, described in newtons; guide recommends generally equal values. | FTS reads both with force units. Zero second values occur in both inspected vehicles; preserve them rather than imposing the guide's recommendation as validity. |
| `r0` | Rest length followed by length where the second stage begins. | FTS reads two distances; TSRE5 independently reads both. Values are not automatically two signed slack limits or two endpoint positions. |
| `CouplingHasRigidConnection` | Guide says set to `1` for rigid connections. | Historical guide record, **not an ORTS-only extension**. FTS uses its Boolean-block reader with a true fallback; original empty-block acceptance is not established here. |

FTS `Coupler.SetSimpleR0` derives a runtime slack quantity and limits it to `0.001`-`0.1` metres. Its `SetSimpleBreak` substitutes `2e7` N for a zero second threshold. These are derived normalization rules, not original serialized defaults or a reason to overwrite the raw pair. The examined setters also reject some negative-sum pairs; parser/setter behavior must not become an invented universal range.

The Open Rails physics manual's **Coupler Slack** section claims compatibility with MSTS, but does not specify this complete file grammar or prove every historical coefficient is consumed. TSRE5's inspected `Eng::load` retains `Type`, `Velocity`, and `r0`, while skipping much of the spring body; agreement on that subset is not independent confirmation of full spring simulation.

### Buffers and extension boundaries

The historical guide's **Buffers** entry explicitly says “Not used.” Nevertheless, both inspected community vehicles serialize a separate wagon-level block:

```text
Buffers (
    Spring (
        Stiffness ( first-value second-value )
        Damping ( first-value second-value )
        r0 ( first-value second-value )
    )
    Centre ( value )
    Radius ( value )
    Angle ( value )
)
```

This records observed structure, not established original buffer physics, units for every child, or proof of runtime use. No corresponding `wagon(buffers...)` handlers were located in the examined FTS wagon parser. Preserve the block and unknown values; do not discard it as redundant or fold it into `Coupling` solely because both contain `Spring`.

Later FTS/Open Rails coupling records such as `ORTSTensionStiffness`, `ORTSCompressionStiffness`, `ORTSTensionSlack`, `ORTSCompressionSlack`, `ORTSTensionR0`, `ORTSCompressionR0`, `ORTSSlack`, and `ORTSBreak` have distinct extension contracts. Several advanced stiffness fields use force readers rather than the legacy N/m reader, so copying their values into legacy `Stiffness` is not a unit-safe conversion. Animation records for couplers and hoses likewise form a separate visual layer; they do not establish legacy physics support. Preserve extension ownership and source spellings.

### Brake equipment and force records

```text
BrakeEquipmentType ( "handbrake, triple_valve, auxilary_reservoir" )
BrakeSystemType ( "Air_single_pipe" )
MaxBrakeForce ( 40kN )
MaxHandbrakeForce ( 12kN )
```

This small invented example demonstrates record shape, not a calibrated vehicle or required combination. `BrakeSystemType` is one system selector; `BrakeEquipmentType` is one string containing a comma-separated list of equipment names, not a counted collection or the same selector. Preserve the historical misspelling `auxilary_reservoir`.

| Family | Guide vocabulary and meaning | Boundary |
| --- | --- | --- |
| Air/vacuum systems | `Air_single_pipe`, `Air_twin_pipe`, `Vacuum_single_pipe`, `Vacuum_twin_pipe` | Guide distinguishes control/supply arrangements. FTS maps both vacuum selectors to its `VacuumSinglePipe` class; this is not proof of identical original behavior. |
| Electrical control | `EP`, `ECP` | Both appear in the historical guide. FTS maps both to `EPBrakeSystem`; original differences are not settled by that alias. |
| Through-piped vehicles | `Air_piped`, `Vacuum_piped` | Guide describes pipe continuity without powered vehicle brakes; not the same thing as deleting the vehicle's brake data. |
| Valves | `triple_valve`, `graduated_release_triple_valve`, `distributor` | FTS maps the latter two to its distributor valve model. Public OR braking documentation describes its own graduated-release behavior; it is not an original valve specification. |
| Reservoirs | `auxilary_reservoir`, `emergency_brake_reservoir` | Guide vocabulary; FTS accepts both `auxilary_reservoir` and corrected `auxiliary_reservoir`. Do not normalize the source spelling away. |
| Handbrake/retainers | `handbrake`, `retainer_3_position`, `retainer_4_position` | Separate equipment flags/selectors. Guide says select only one retainer type; preserve conflicting input and diagnose it instead of silently choosing one. |
| Other historical options | `vacuum_brake`, `ep_brake`, `ecp_brake` | Listed in the guide, but not explicit cases in the examined FTS equipment switch. Preserve them; selection of a working system is not proof these options had an effect. |

The guide's equipment examples also use inconsistent `vacuum` / `vacuum_brake` and `ep_brakes` / `ep_brake` spellings. These are documentary variants, **not independently verified aliases**. The current public OR manual mentions `Distributing_Valve`, which is not an explicit case in the examined FTS switch; published Open Rails behavior and this FTS revision must remain distinct.

FTS lowercases equipment, removes spaces, then splits on commas. Valve and retainer selections can be overwritten by later recognized entries; unrecognized equipment has no explicit branch in that switch. Its system factory falls back to a transfer-pipe model for unhandled selectors. These are implementation observations, not original error handling or evidence that unknown values are valid. Validate unknowns and conflicts explicitly.

`MaxBrakeForce` and `MaxHandbrakeForce` are forces, not pressures, percentages, or mass values. The guide gives N/kN examples; FTS reads both using force units (bare values default to N, `kN` multiplies by 1000). The guide's force entries are labeled “Engine” in its section column despite describing wagon braking and passenger/freight handbrakes; actual wagon-level readers and the observed carriage corroborate common-block placement. Do not relocate them into the powered `Engine` block based on that table column alone.

The observed carriage repeats `MaxBrakeForce` as `40kN` and `40000N`. These normalize equally in FTS, but repeated source records are still distinct; preserve order rather than treating equivalent values as permission to deduplicate. The observed `EP_brake` equipment string and `EP` system selector also demonstrate that these are separate fields. Handbrake equipment and maximum force must be validated separately; either one alone does not establish a working handbrake.

The public OR manual explicitly describes its own braking physics, so its runtime defaults and enhancements must not be presented as a complete original MSTS braking specification. See [[coupling and brake evidence|MSTS-Research-Sources#coupling-and-brake-foundation-evidence]] for provenance and unresolved claims.

### Pneumatic pressures, rates, and reservoirs

These common `Wagon` children describe vehicle brake response, not the driver's lever:

```text
BrakeCylinderPressureForMaxBrakeBrakeForce ( pressure )
TripleValveRatio ( ratio )
MaxReleaseRate ( pressure-per-second )
MaxApplicationRate ( pressure-per-second )
MaxAuxilaryChargingRate ( pressure-per-second )
EmergencyResCapacity ( volume )
EmergencyResChargingRate ( pressure-per-second )
EmergencyResVolumeMultiplier ( ratio )
```

This inventory is not a required combination for every brake system. The recovered guide's parameter entries document air-brake quantities; the active brake-system reader determines which fields and units the examined simulator actually consumes.

| Record | Historical guide meaning | Examined FTS air-reader interpretation |
| --- | --- | --- |
| `BrakeCylinderPressureForMaxBrakeBrakeForce` | Cylinder pressure needed for maximum brake force, PSI | Pressure-default-PSI reader; reference/maximum cylinder pressure, not the force value itself. Preserve the duplicated `Brake` spelling. |
| `TripleValveRatio` | Relates reservoir/cylinder volumes and pressure response; guide illustrates 1 PSI pipe reduction producing 2.5 PSI cylinder rise for ratio 2.5. | Dimensionless auxiliary-to-cylinder volume ratio. The guide says “between” volumes without an unambiguous numerator; the direction here is derived from the FTS model, not that phrase alone. |
| `MaxReleaseRate` | Maximum cylinder pressure decrease per second | PSI/s-default pressure-rate reader. |
| `MaxApplicationRate` | Maximum cylinder pressure increase per second | PSI/s-default pressure-rate reader. |
| `MaxAuxilaryChargingRate` | Auxiliary reservoir charging pressure rate | PSI/s-default pressure-rate reader; retain historical `Auxilary`. |
| `EmergencyResCapacity` | Emergency reservoir capacity in cubic feet | Cubic-feet-default volume reader, subsequently converted to internal cubic metres. Not a pressure or dimensionless multiplier. |
| `EmergencyResChargingRate` | Emergency reservoir pressure increase per second | PSI/s-default pressure-rate reader. |
| `EmergencyResVolumeMultiplier` | Emergency reservoir volume divided by auxiliary reservoir volume | Dimensionless ratio; distinct from absolute `EmergencyResCapacity`. |

The guide labels these entries “Engine” in its section column, but the FTS readers consume them under `wagon(...)`, and both previously identified community vehicles place the pressure/rate/reservoir records in their common wagon blocks. Treat this as a documented ownership conflict, not a reason to move the fields into the powered block. Original requiredness, default values, interactions when both volume and ratios are present, and malformed-record handling remain open.

**Air versus vacuum:** FTS `VacuumSinglePipe.Parse` reads the same cylinder-pressure token with an **inHg-default** pressure reader, and `MaxReleaseRate` / `MaxApplicationRate` with **inHg/s-default** readers. These normalize into PSI-based internal values; property names ending `PSI` do not identify the serialized unit. Do not interpret all bare brake pressures as PSI or apply the air field inventory wholesale to vacuum stock. Gauge pressure, vacuum magnitude, absolute pressure, and pressure differences also need separate domain labels; no universal conversion to absolute pressure is implied here.

FTS routes otherwise-unhandled wagon tokens to the currently constructed brake-system parser. Consequently, `BrakeSystemType` and field order can affect consumption in that implementation. Preserve record order and unknown fields; do not infer original MSTS order tolerance from a modern successful load.

**Unprefixed extension:** `BrakePipeVolume` is marked Open Rails-specific in the examined air and vacuum readers. The public OR manual documents wagon pipe volume in cubic feet. The spelling has no `ORTS` prefix, so absence of that prefix does not prove original MSTS provenance. Likewise `BrakeDistributorReleaseRate` / `BrakeDistributorApplicationRate` are aliases for cylinder rates in the examined air reader; original acceptance is not established here. ORTS-prefixed reservoir, cylinder, relay-valve, and timing records belong in an extension layer rather than being silently added to the historical inventory.

The public manual's **Native Open Rails Braking Parameters** says its own defaults replace MSTS parameters in parts of its model while retaining the two historical charging-rate parameters for release. This is a published implementation boundary, not permission to delete other historical records. The examined FTS parser still reads them; reading a value, retaining it in a model, and using it in every operating state are different claims.

Observed content supports the structure, not calibration: the identified `30000` engine and carriage both have bare `70` cylinder pressure and `15` rates, with emergency capacities `8` and `7`. No vacuum sample or original-runtime experiment is claimed for this increment. Preserve raw values, suffixes, repeated records, and absent-versus-explicit state rather than replacing them with simulator defaults.

### Locomotive brake-controller boundary

Controller configuration lives in the powered top-level `Engine` block. It is separate from wagon cylinder response and from `.cvf` gauge/lever graphics:

| Engine record family | Role and unit boundary |
| --- | --- |
| `TrainBrakesControllerMaxSystemPressure`, `EngineBrakesControllerMaxSystemPressure` | Controller system-pressure settings; FTS uses PSI-default readers. |
| `TrainBrakesControllerFullServicePressureDrop`, `EngineBrakesControllerFullServicePressureDrop` | Pressure reductions, not absolute reservoir volumes or lever positions; FTS uses PSI-default readers. |
| `TrainBrakesControllerMinPressureReduction`, `EngineBrakesControllerMinPressureReduction` | Minimum pressure reductions, read with PSI defaults by FTS. |
| `TrainBrakesControllerMaxApplicationRate` / `MaxReleaseRate` / `MaxQuickReleaseRate` / `EmergencyApplicationRate` | Full record names retain the `TrainBrakesController` prefix; FTS uses PSI/s-default readers. These are not the unprefixed wagon cylinder-rate fields. |
| Corresponding `EngineBrakesController...` rate fields | Separate locomotive/independent-brake controller parameters, also PSI/s-default readers in FTS. |
| `EngineControllers ( Brake_Train ... Brake_Engine ... )` | Train and locomotive brake control ranges/notch declarations. Values are control positions, not pressure values. |

The historical guide has PSI/PSI-per-second controller descriptions, but some locomotive-controller text repeats train-pipe wording. Do not infer an identical pneumatic circuit for independent and train brakes from that wording. In the examined FTS `ScriptedBrakeController.Parse`, these controller fields use PSI-default categories even though the vacuum **wagon** fields use inHg defaults. Suffix acceptance and runtime conversion must therefore be checked by exact owner/consumer, not by the train's label alone.

The guide's **VarControl** section defines this structural contract inside `EngineControllers`:

```text
Brake_Train ( minimum maximum step initial
    NumNotches ( declared-count
        Notch ( position smooth-flag function-token )
        ... further ordered notches ...
    )
)
```

`Brake_Engine` has the same control shape. The guide requires notch positions within the control range and in increasing order; smooth flag `0` denotes a notch and `1` smooth movement toward the next position. The function token selects brake behavior; preserve its spelling, order, and association rather than treating it as a display label. The initial value is a control position, not a pressure or percentage to normalize automatically. Validate declared count independently from physical entries. This increment documents the boundary and shape, not the complete historical notch-function enumeration or every controller default.

The OR physics manual's **Open Rails Braking** distinguishes a controller's graduated-release notch capability from the car valve's ability to perform graduated release. One does not guarantee the other. Engine reservoir/compressor/ejector records, brake-pipe propagation, full notch-function grammar, scripted-controller extensions, and dynamic/air brake blending require separate coverage. See [[pneumatic and controller evidence|MSTS-Research-Sources#pneumatic-brake-and-controller-evidence]].

### Engine-side air supply and pipe propagation

The recovered guide places the following air-supply records in the powered `Engine` block. Its publisher is unverified, so treat the descriptions as a historical reference rather than a proven MSTS contract. The separate common-`Wagon` brake-response records above describe a vehicle's reservoirs, cylinder response, and rates; they are not the locomotive's main reservoir or compressor.

| `Engine` record | Guide description | Examined FTS reader |
| --- | --- | --- |
| `AirBrakesMainResVolume` | Main air-brake reservoir volume, ft³ | Reads volume with ft³ as the default and stores normalized m³. |
| `AirBrakesMainMaxAirPressure` | Maximum main-reservoir pressure; compressor stops at the threshold | Reads pressure with PSI as the default. |
| `AirBrakesCompressorRestartPressure` | Pressure threshold below which the compressor restarts; guide recommends 5-10 PSI below maximum pressure | Reads pressure with PSI as the default. The guide's suggested difference is not an enforced range in the inspected parser. |
| `AirBrakesAirCompressorPowerRating` | Name says “power rating,” but the guide prose describes a filling rate in ft³/s | FTS reads a volume with ft³ default into a property named as a volumetric rate. The name/prose/unit dimensional mismatch should be retained, not silently corrected. |
| `AirBrakesIsCompressorElectricOrMechanical` | `0` electric, `1` mechanical | FTS reads an integer and treats `1` as mechanical. |
| `AirBrakeMaxMainResPipePressure` | Maximum main-reservoir-pipe pressure; guide says zero is ignored | FTS reads PSI-default pressure. Do not confuse it with `BrakePipeVolume` or a train-pipe service pressure. |
| `TrainPipeLeakRate` | Air leakage rate, PSI/s, associated with a vehicle | FTS reads an air pressure-rate value with PSI/s default. This evidence does not settle leakage ownership or original train-level aggregation. |
| `VacuumBrakesVacuumPumpResistance` | Vacuum-pump resistance force, newtons | FTS reads force; this is not itself a vacuum level, reservoir volume, or pressure-change rate. |

This separates three different quantities: locomotive main-reservoir capacity/pressure, the compressor's charging behavior, and the connected train brake-pipe volume/pressure response. FTS marks wagon `BrakePipeVolume` as Open Rails-specific; it reads it in ft³ and normalizes it, while the AirSinglePipe model constructs a fallback pipe volume from car length when that extension is absent. Preserve the raw owner and token: equal-looking pressure values on engine controller settings and wagon brake-system records do not thereby share a system boundary.

In the examined FTS runtime, a mechanical diesel/control-vehicle compressor may scale its charge rate by diesel-engine RPM. Compressor on/off events are tied to restart/max-reservoir thresholds and auxiliary power; connected air-pipe pressure changes are propagated between adjacent cars subject to hose and angle-cock state, with pipe volumes affecting pressure redistribution. This is a description of the inspected FTS model only. It is not evidence that MSTS used the same propagation algorithm or consumed each field identically.

The guide's small/large vacuum-ejector records connect steam-use and vacuum-achievement quantities to steam-brake operation; the separate electric/mechanical vacuum-pump resistance field is a force. FTS parses selected ejector consumption records in the engine steam path and parses `VacuumBrakesVacuumPumpResistance` as force, but the available evidence does not establish original vacuum-reservoir defaults, pump/ejector interaction, or a full pressure-propagation model. Keep air compressor, vacuum pump, steam ejector, and wagon brake response separate in schemas and units.

### Brake-controller function tokens

`Brake_Train`, `Brake_Engine`, and `Brake_Brakeman` notches are ordered controller states, not a universal brake-valve enum. The recovered parameter guide establishes tuple shape and increasing positions; a community Open Rails brake-controller guide maps named valve positions to token strings and explicitly warns that the sequence is brake-valve-specific. Its G-6 example uses `TrainBrakesControllerOverchargeStart` with the visible label “Release,” whereas its A-6 automatic-valve table uses `TrainBrakesControllerReleaseStart` for “Release” and `TrainBrakesControllerRunningStart` for “Running.” These are documented profile examples, not proof that one token name has a universal prototype meaning.

The same community guide describes G-6 positions **Release**, **Running**, **Lap**, and **Emergency**, and the A-6/ET automatic and independent controllers include differing release, lap, slow/fast application, and service functions. `ORTSLabel` is a display label for the cab/controller presentation; do not substitute it for the notch function token. Preserve the complete ordered token sequence, values, smooth flags, labels, and controller owner.

FTS's `MSTSNotchController` strips optional `TrainBrakesController`, `EngineBrakesController`, or `BrakemanBrakesController` prefixes and maps a finite set of suffixes to its runtime states, including release/running/lap, service/emergency, vacuum, straight-brake, overcharge, and SME variants. An unknown function is logged and represented by a dummy state in that model. FTS also consumes the `NumNotches` integer but builds its list from the following records; neither behavior establishes MSTS's acceptance/count rules. Use the source register's derived-reader link for the exact FTS mapping; retain unrecognized source strings in preservation tools rather than normalizing them to this runtime enum.

For schema interpretation, first resolve the control owner (`Brake_Train` vs. `Brake_Engine` vs. `Brake_Brakeman`), then the function token and ordered position, then the active `BrakeSystemType` and vehicle-side response records. A controller notch does not, on its own, define a brake-pipe pressure, and a valve's graduated/self-lapping state does not prove every car brake valve supports graduated release.

## Engine-specific records

The engine block's child `Type` selects additional records and runtime subsystems, conventionally `Steam`, `Diesel`, or `Electric` in the historical guide. `Control` is producer-dependent; the selector is not the positional engine identity.

| Category | Typical groups | Evidence boundary |
| --- | --- | --- |
| Steam | boiler/fire/water, tender capacities, cylinder geometry, regulator and cutoff | Historical guide and community sample compared with derived model below; original defaults, auxiliaries, and complete steam grammar remain open. |
| Diesel | performance, idle/max RPM and change rate, fuel, transmission and gearbox; separate governor and advanced engine extensions | Historical guide, community sample, limited independent TSRE5 reading, and derived FTS/Open Rails behavior compared below. Oil pressure, temperature, exhaust, and detailed engine curves remain follow-ups. |
| Electric | shared performance/current records, pantograph controller, route supply; separate circuit-breaker and scripted-supply extensions | Historical guide, community sample, partial independent reader, and derived runtime boundaries compared below; original electrical defaults remain open. |
| Control | control-trailer gearbox, cab, power-supply, and traction cut-off records | Producer-dependent; do not treat a control vehicle as a powered engine without checking its category. |

Common power and fuel records include `MaxPower`, `MaxForce`, `MaxCurrent`, `MaxDieselLevel`, and diesel consumption values. FTS/Open Rails associate these with power, force, current, and volume units, but the original MSTS accepted ranges, default values, and unit suffix behavior are not fully established.

Records beginning with `ORTS` or nested in `ortsdieselengines`, `ortsmasterkey`, or `ortscircuitbreaker` are Open Rails extensions unless independent original-content evidence demonstrates otherwise. Preserve them in an extension layer.

### Diesel performance and RPM

Diesel propulsion records belong in the powered top-level `Engine ( engine-id ... )` with `Type ( Diesel )`, beside—not inside—the common wagon definition. The following is an inventory, not a complete calibrated engine:

```text
Type ( Diesel )
MaxPower ( power )
MaxForce ( force )
MaxContinuousForce ( force )
MaxVelocity ( speed )
DieselEngineIdleRPM ( rpm )
DieselEngineMaxRPM ( rpm )
DieselEngineMaxRPMChangeRate ( rpm-per-second )
DieselEngineSpeedOfMaxTractiveEffort ( speed )
```

| Record | Historical guide meaning | Examined implementation boundary |
| --- | --- | --- |
| `MaxPower` | Maximum locomotive output, described in kW | FTS power reader normalizes to W; bare values default to W, not kW. TSRE5 independently reads the field. Public OR documentation interprets it as power at the rail, distinct from prime-mover shaft power. |
| `MaxForce` | Maximum force, described in kN | FTS force reader normalizes to N, with bare N default. TSRE5 independently reads it. Not a power or adhesion coefficient. |
| `MaxContinuousForce` | Maximum continuously sustainable force, described in kN | FTS force reader. Do not substitute it for starting `MaxForce` or derive one from the other without provenance. |
| `MaxVelocity` | Guide describes the speed before power cut-out, with an MPH example | FTS generic speed reader has a bare m/s default. Not the two-value consist `MaxVelocity` or proof of identical cut-out logic in every simulator. |
| `DieselEngineIdleRPM` / `DieselEngineMaxRPM` | Prime-mover idle/maximum revolutions per minute | FTS reads plain numeric values with `Units.None`, retained as RPM. This does not establish acceptance of an attached `rpm` suffix or normalize them into wheel speed. |
| `DieselEngineMaxRPMChangeRate` | Maximum RPM change in one second | FTS plain numeric reader; RPM/s is the guide's semantic quantity, not a generic speed or acceleration suffix contract. |
| `DieselEngineSpeedOfMaxTractiveEffort` | Guide explicitly gives MPH | FTS uses a generic speed reader (bare m/s), storing it in a continuous-force-speed field. Preserve the named historical record and explicit suffix rather than inferring a shared unsuffixed convention. |

Guide units describe authoring quantities, while FTS defaults describe a particular reader. The guide's typical values are not mandatory ranges. Preserve explicit suffixes and distinguish engine RPM, vehicle speed, power, force, and thermal/continuous limits; successful parsing does not prove that a simulator uses all limits in the same way.

`ORTSDieselEngineGovernorRPM` is an examined FTS extension, not a historical `DieselEngineGovernorRPM` token established by the guide. Likewise `ORTSDieselEngineMaxPower` represents shaft power in public OR documentation, not an interchangeable spelling for legacy `MaxPower`. Source values must not be copied between the two merely because both are power.

### Diesel fuel records

| Record | Quantity | Evidence and unit boundary |
| --- | --- | --- |
| `MaxDieselLevel` | Fuel capacity, not percentage remaining | Guide says gallons without identifying US versus imperial. FTS volume reader defaults bare values to litres; `gal` / `gals` / `g-us` mean US gallons, `g-uk` imperial gallons. |
| `DieselUsedPerHourAtIdle` | Fuel volume consumed over an hour at idle | Guide says gallons per hour in meaning, while serialized values are read by FTS's **volume**, not volume-rate, reader. |
| `DieselUsedPerHourAtMaxPower` | Fuel volume consumed over an hour at maximum power | Same reader boundary; the hour denominator belongs to the field semantics. Do not invent a `/h` suffix grammar from the name. |

FTS normalizes these volumes to litres; its diesel runtime converts hourly consumption to litres/second when computing flow. That later calculation is not a change to the source time basis. Activity initial-fuel settings and current tank contents are distinct from reusable capacity and consumption endpoints.

Observed community `ASM - GE U20C/U20FdC52.eng` uses `4720gal` capacity and `60gal` / `10gal` hourly endpoints. This corroborates explicit volume suffixes in these fields, not the correctness of the calibration or original meaning of every gallon spelling. The recovered guide and modern reader do not independently settle original bare-volume or imperial-gallon handling.

### Diesel transmission and gear records

The guide's **DieselEngineType** entry lists `electric`, `hydraulic`, and `mechanical` as drive systems. This is separate from `Type ( Diesel )`, which selects the locomotive family. No `DieselEngineType` handler was located in the examined FTS rolling-stock search; its explicit transmission selector is `ORTSDieselTransmissionType`. Do not silently rewrite the historical record as an extension or assume matching strings imply matching simulation.

Gearbox records are flat children of `Engine`, not an invented `GearBox ( ... )` wrapper:

```text
GearBoxNumberOfGears ( gear-count )
GearBoxDirectDriveGear ( gear-number )
GearBoxOperation ( automatic-or-manual )
GearBoxEngineBraking ( braking-selector )
GearBoxMaxSpeedForGears ( speed-1 ... speed-n )
GearBoxMaxTractiveForceForGears ( force-1 ... force-n )
GearBoxOverspeedPercentageForFailure ( percentage )
GearBoxBackLoadForce ( force )
GearBoxCoastingForce ( force )
GearBoxUpGearProportion ( proportion )
GearBoxDownGearProportion ( proportion )
```

| Record/group | Meaning and preservation |
| --- | --- |
| `GearBoxNumberOfGears` | Number governing gear arrays. FTS reads an integer and later reads exactly this many entries from each legacy speed/force list. Retain ordering and validate length against the declared count; do not silently pad/truncate source data. |
| `GearBoxDirectDriveGear` | Guide's direct-drive gear number. Original index base, neutral handling, and invalid-value behavior remain open here. |
| `GearBoxOperation` | Guide selectors `automatic` / `manual`; retain raw spelling. |
| `GearBoxEngineBraking` | Guide selectors `direct_drive`, `all_gears`, `none`; separate from dynamic-brake and pneumatic equipment. |
| `GearBoxMaxSpeedForGears` | Per-gear speed at maximum engine RPM. FTS uses **MPH-default** speed readers, unlike generic `MaxVelocity`; guide entry does not independently state the list unit. |
| `GearBoxMaxTractiveForceForGears` | Per-gear force list; FTS uses force readers and explicitly comments that this record is retained for legacy reasons. Parsing is not proof of unchanged modern force calculation. |
| `GearBoxOverspeedPercentageForFailure` | Percentage threshold; guide typical values are above 100, not a normalized 0-1 fraction. |
| `GearBoxUpGearProportion` / `GearBoxDownGearProportion` | Automatic-shift proportions of maximum RPM, described by guide as 0-1. Not the percentage scale above. |
| `GearBoxBackLoadForce` / `GearBoxCoastingForce` | FTS force readers. The guide leaves back-load meaning blank and describes coasting resistance; back-load semantics remain implementation-dependent rather than inferred from the name alone. |

FTS reads these lists using the current gear count, so ordering/count affects its model. Its fallback/default-filled arrays are not evidence of original malformed-list tolerance. No gearbox-bearing corpus sample or original MSTS shift/failure experiment was introduced in this increment.

The public OR manual's **ORTS Specific Diesel Engine Definition** says it synthesizes a single engine from legacy fields when no extended definition exists, and may generate generic characteristics. `ORTSDieselEngines`, its nested torque/power/fuel curves, extended governor/clutch/gearbox parameters, and starter logic are a separate derived model—not a newly recovered original MSTS schema. TSRE5 corroborates only broad engine identity/type and scalar power/force/speed parsing in the examined reader, not a complete independent diesel solver.

For validation, retain raw fields and list order, diagnose inconsistent counts and idle/max RPM ordering, and keep physical calibration checks separate from syntax acceptance. Original defaults, power-cut behavior, fuel mapping, transmission support, and multi-engine semantics remain open. Source identities and the observed sample hash are in [[diesel propulsion evidence|MSTS-Research-Sources#diesel-propulsion-evidence]].

### Electric performance, current, and route supply

An electric locomotive uses the same sibling `Wagon` / `Engine` structure described above, with `Engine/Type ( Electric )`. It does not introduce a top-level `Electric` block. The recovered guide and observed community vehicle establish the following small inventory; placeholders are descriptive, not a runnable calibration:

```text
Engine ( engine-id
    Wagon ( vehicle-id )
    Type ( Electric )
    MaxPower ( power )
    MaxForce ( force )
    MaxContinuousForce ( force )
    MaxVelocity ( speed )
    MaxCurrent ( current )
)
```

The shared `MaxPower`, `MaxForce`, `MaxContinuousForce`, and `MaxVelocity` quantities and FTS W/N/m/s defaults are described under [performance records](#diesel-performance-and-rpm); they are not diesel-only tokens. The public OR manual's **Electric Locomotives** section describes a default pulling-power calculation based on power/force and throttle/reverser, with optional traction characteristics. This is derived simulation behavior, not a recovered original electrical circuit model.

| Concern | Source record and boundary |
| --- | --- |
| Current | `Engine/MaxCurrent`: guide calls this maximum locomotive current and illustrates `1000A`. FTS uses `Units.Current`, accepting bare amperes, `A`, and `amps`. TSRE5 independently reads `MaxCurrent`; this is not independent corroboration of a current-limited traction solver. |
| Current display | Examined FTS ammeter/load-meter paths scale force by `MaxCurrent`; some substitute cab gauge range when it is zero. A displayed current is therefore not necessarily independently solved line or motor current, and the cab fallback is not an original file default. |
| Line voltage | Route `.trk` `MaxLineVoltage`, not an established `Engine/MaxVoltage` field. FTS's scripted electric supply obtains line voltage from route conditions and treats it as volts; its legacy route reader uses `Units.None`, not the generic voltage-suffix reader. Original suffix/default behavior remains unresolved. |
| Electrification | Route `Electrified` and `OverheadWireHeight` describe separate route concerns; see [route metadata](MSTS-Route-Definition#root-fields). They are not vehicle voltage/frequency selectors or proof of contact at a specific pantograph. |

Do not infer electrical input power as `MaxCurrent * MaxLineVoltage` and overwrite `MaxPower`: losses, motor/line current distinction, power factor, and supply-system modeling are not specified by these fields. No original per-vehicle AC/DC/frequency schema is established by the consulted sources. No `Engine/MaxVoltage`, `Engine/Voltage`, or `Engine/Frequency` handler was located in the examined FTS rolling-stock search; that scoped absence is not proof that no producer ever emitted such records.

Previously identified community `30000/30000.eng` contains `Type ( Electric )`, `780kW`, `150kN` maximum force, `170kN` continuous force, `74.56mph`, and `2000A`. Its continuous force exceeds maximum force and the force values carry estimate comments. Preserve this discrepancy; parseability is not calibration validity or authority to silently swap values.

### Pantograph controller and animation boundary

The guide's **Engine controllers** section lists electric **Pantograph** as `PantographToggle1`, using the **TwoState** controller form. It describes three ordered values as on, off, and default; retain that wording rather than assuming conventional numeric truth values. The community electric sample independently contains this child of `EngineControllers`:

```text
EngineControllers (
    PantographToggle1 ( 0 1 0 )
)
```

This is a controller declaration, not a pantograph count, a voltage, or a three-position selector. In the examined FTS locomotive parser no explicit `EngineControllers/PantographToggle1` handler was found; its runtime commands operate a separate pantograph subsystem. Preserve the historical declaration even if a derived reader does not model it directly.

Keep controller definition, cab-view indication/control, shape animation, commanded raising/lowering, and electrical availability distinct. The public OR manual explicitly says the simulator does not know the pantograph's up/down position in the 3D model and provides a separate delay. Neither the declaration above nor a visible raised animation alone establishes supply availability. Original animation naming/key conventions and exact startup-state behavior remain follow-ups.

### Electric power-control and extension boundaries

Two historical engine-level interlock records also apply to diesel: `DoesBrakeCutPower ( flag )` and `BrakeCutsPowerAtBrakeCylinderPressure ( pressure )`. The guide describes brake application cutting traction and an engine-cylinder pressure threshold. FTS reads the first as Boolean and the second as PSI-default pressure; the guide's threshold entry does not itself state the unit. These are distinct from dynamic braking, line voltage, and circuit-breaker state. `ORTSBrakeCutsPowerAtBrakePipePressure` / `ORTSBrakeRestoresPowerAtBrakePipePressure` are separate extensions using brake-pipe pressure, not interchangeable cylinder-pressure aliases.

| Extension | Owner and serialized shape | Evidence boundary |
| --- | --- | --- |
| `ORTSPantographs` | Common `Wagon` child, containing repeated `Pantograph ( Delay ( time ) )` blocks; no leading count | Public OR manual and FTS `Pantographs.Parse`; `Delay` uses time units (seconds default). May be on an unpowered wagon. Do not relocate it into `EngineControllers` or invent a leading count. |
| `ORTSCircuitBreaker` | `Engine` scalar string, e.g. `Manual` or a script name | Public OR manual describes automatic/manual or scripted behavior. Not an original circuit-breaker grammar. |
| `ORTSCircuitBreakerClosingDelay` | `Engine` time value | Derived closing delay, separate from pantograph motion delay. |
| `ORTSPowerSupply` | `Engine` script-name string | Derived customization, not a legacy supply-voltage field. |
| `ORTSPowerOnDelay` / `ORTSAuxPowerOnDelay` | `Engine` time values | Separate main and auxiliary supply delays; FTS time readers normalize to seconds. |

FTS's examined default supply script filters route voltage toward the pantograph when up; other pantograph states turn supply off. A closed circuit breaker starts main/auxiliary delay timers. These are default-script behaviors that custom scripts can replace, not original MSTS guarantees or a complete catenary-contact simulation. Its pantograph parser rejects an explicitly empty extension block, while initialization supplies at least two runtime pantographs; neither behavior defines the number physically present in a legacy shape. Public OR documentation additionally describes third/fourth pantographs and selectors, which must remain version-specific extension coverage.

Validation should report inconsistent performance values, distinguish source current from derived display current, retain controller tuples and unknown records, and check extension ownership without imposing modern defaults on legacy content. Original current limiting, electrification enforcement, voltage/frequency compatibility, pantograph numbering/startup, and brake-interlock timing remain open. See [[electric propulsion evidence|MSTS-Research-Sources#electric-propulsion-evidence]] for source identities and limitations.

### Steam boiler, fire, and water records

Steam-specific physical parameters are children of the powered `Engine ( engine-id ... Type ( Steam ) ... )`, not an invented `Steam` wrapper or the separate tender's common `Wagon` block. The guide's entries and observed content establish the following core inventory. Preserve source units: historical authoring quantities do not necessarily match modern bare-value defaults.

| Record | Historical guide quantity | Examined FTS boundary |
| --- | --- | --- |
| `BoilerVolume` | Usable boiler water-space volume, cubic feet | `VolumeDefaultFT3` reader, retained as ft³. Not tender capacity or a firebox area. |
| `MaxBoilerPressure` | Maximum boiler pressure, PSI | PSI-default pressure reader. Public OR manual calls it working **gauge** pressure; original gauge/absolute handling remains separately unverified. |
| `MaxBoilerOutput` | Maximum steam production, pounds/hour | No explicit legacy handler located in examined steam parser; its similarly named runtime quantity is calculated. Not locomotive power in watts. |
| `BoilerEffectivity` | Factor changing how readily the fire reaches maximum steam generation | Guide describes a tuning factor, not a physical percentage conversion with an enforced 0-1 range. No explicit handler located in examined steam parser. |
| `CoalBurnage` | Coal consumption per horsepower-hour, lb/hp/h | Preserve historical spelling and compound quantity; no explicit handler located in examined steam parser. Not a simple tank-volume/hour field. |
| `MaxFireMass` / `IdealFireMass` | Maximum fuel on the fire / fire mass for greatest output; guide explicitly gives pounds for maximum, not separately for ideal | No explicit legacy handlers located in examined steam parser; modern fire masses are derived from its grate/fuel model. Explicit `lb` occurs on both fields in the observed sample. |
| `MaxWaterMass` | Water mass between zero gauge-glass indication and maximum level | Guide entry does not identify a unit. Observed sample uses `lb`. Not all boiler water, not tank volume, and not a boiler fill fraction. No explicit handler located in examined steam parser. |
| `ShovelCoalMass` | Coal per shovel, pounds | FTS uses a mass reader, whose bare default is kg rather than lb. |
| `MaxTenderCoalMass` / `MaxTenderWaterMass` | Tender supply capacities, pounds | Engine-level mass readers normalize to kg; bare default kg. Water is a **mass**, not automatically a gallon volume. |

Fire mass, fuel held in the tender, boiler water, and tender water are distinct stores. Activity/runtime initial amounts are not reusable capacity declarations. A separate tender `.wag` still needs its own shape, mass, and consist placement; the word “Tender” in an engine field does not itself resolve a tender filename.

Observed community `310/310.eng` uses a cubic-foot boiler-volume expression, `213psi`, `30000lb/h` output, `4.1lb/hp/h` coal burnage, and suffixed boiler/tender mass fields. It also contains a quoted `MaxFireMass` payload with an inline annotation, rather than just a clean numeric token. Preserve that raw spelling and quoting; this observation is not a tested guarantee of comment/suffix acceptance in original MSTS.

### Steam cylinders, regulator, and cutoff

| Record | Historical meaning | Preservation / reader boundary |
| --- | --- | --- |
| `NumCylinders` | Number of cylinders | FTS integer reader. Do not replace count with axle count or encode a cylinder arrangement implicitly. |
| `CylinderStroke` / `CylinderDiameter` | Stroke length and bore diameter, inches | FTS generic distance readers default bare values to metres. The sample explicitly uses `26in` / `19in`; do not strip suffixes under an assumed universal inch default. |
| `CylinderVolume` | Combined swept volume of cylinders, cubic feet | Guide calculation is cylinder count × circular bore area × stroke, with inch dimensions converted to ft³. No explicit handler located in examined steam parser; retaining geometry does not authorize discarding this source field. |
| `CylinderEffectivity` | Guide's steam-use tuning factor for work done; larger means more steam used | Not an ordinary efficiency fraction. No explicit handler located in examined steam parser. |

The guide lists separate **Regulator** and **Reverser / Cutoff** controls. The regulator admits steam; cutoff controls the part of the stroke during which steam is admitted and is associated with forward/reverse setting. The guide's **CutoffSmallestSetting** prose calls cutoff “another term for the regulator”; this conflicts with its own separate controller inventory and should not be adopted as a schema equivalence.

Both are **VarControl** children of `EngineControllers`: minimum, maximum, step, and initial value followed by notch data, not top-level boiler parameters. A short illustrative shape, also observed in the community sample, is:

```text
EngineControllers (
    Regulator ( 0 1 0.025 0
        NumNotches ( 0 )
    )
    Cutoff ( -0.75 0.75 0.01 0
        NumNotches ( 0 )
    )
)
```

These positions are dimensionless, not a PSI scale or whole-number percentages; the signed cutoff range is distinct from regulator opening. FTS maps `Regulator` into its throttle controller and `Cutoff` into a separate steam controller. The guide's controller form and FTS reader also support notches; preserve the declared count and each notch's association. The examined generic FTS reader reads the count but builds its list from encountered blocks, so it is not a strict count validator.

Historical regulator-shaping fields are separate `Engine` children: `RegulatorValveType` (`single_port` / `twin_port`), `RegulatorSecondValveStartPosition`, `RegulatorPilotValveExponent`, `RegulatorSecondValveExponent`, `RegulatorPilotValveFullOpenning`, and `RegulatorMainValveInitialOpenning`. The guide describes valve transition/opening proportions and response exponents; the sample contains the twin-port group. Preserve the misspelled **Openning**. No explicit handlers for this group were located in the examined FTS steam parser, so successful modern locomotive loading is not evidence of the same valve response.

FTS additionally dispatches `EngineControllers/Injector1Water`, `Injector2Water`, `Blower`, `DampersFront`, `Shovel`, and `FireDoor` to steam controllers; these names also occur in the sample. Controller position is not itself injector delivery, draught, or fuel mass flow. Injector sizing/steam use, rear-damper behavior, cylinder cocks, ejectors, safety valves, priming, and exhaust require further field-level coverage.

### Steam auxiliaries and operating limits

These entries are historically documented or observed in `.eng`, but their acceptance and runtime behavior are not uniform across examined modern readers. Names in this table preserve the original spelling.

| Record | Historical meaning and units | Evidence boundary |
| --- | --- | --- |
| `InjectorSizes` | Two injector-cone sizes; guide gives integer values, sample uses `11mm` and `12mm` | Guide/sample agree on a pair, but disagree or leave ambiguous whether serialized unit is implicit or suffix-bearing. Do not equate directly to ORTS `ORTSInjectorSize ( x, y )`, which public documentation defines in millimetres. |
| `InjectorTypes` | Per-injector selector: `0` live steam, `1` exhaust steam | Preserve pair/order and unknown values. Public OR manual documents these legacy values as fallback when `ORTSInjectorTypes` is absent; that is derived precedence, not proof of original defaults. |
| `InjectorLimits1` / `InjectorLimits2` | Three values: minimum steam pressure, minimum and maximum water-control proportion; guide assigns PSI to the first and 0–1 to the latter values | Preserve tuple shape and pair identity. The guide's “water ... present in the system” phrase is ambiguous about whether it means valve position, system water fraction, or both; its next sentence calls them valve settings. |
| `ExhaustLimit` | Maximum steam mass passing from cylinders to chimney per hour, pounds/hour | Sample uses `32500lb/h`. Preserve as mass flow, not cylinder pressure or boiler output. No explicit source handler located in examined FTS steam parser. |
| `SafetyValvesSteamUsage` | Steam consumed if the safety valves blow, pounds/hour | Sample uses `8000lb/h`. This is an operating consumption quantity, not a valve pressure threshold or a safety-valve opening pressure. |
| `PrimingFactor` | Sensitivity/severity factor when boiler water carries into steam pipes | Guide says it affects severity, not the threshold at which priming begins. Sample uses `1`; modern OR manual's water-level thresholds are a separate derived operating model. |
| `SteamMinPrimingLevel` | Lowest level at which priming occurs on level track | Guide gives a 0.8–1.2 range but does not define a serialized unit or reference scale precisely. Do not interpret as a guaranteed percentage or transfer ORTS 90%/91% messages into MSTS semantics. |
| `BlastExponent` | Shapes exhaust-steam effect on fire; guide says lower values increase the positive effect | Sample uses `0.95`; unitless tuning factor. No explicit handler located in examined FTS steam parser. |
| `CylinderCocksPowerEfficiency` | Proportion of power retained while cylinder drain cocks are open | Guide gives a proportion; sample uses `0.9`. Keep distinct from the `EngineControllers/CylinderCocks` open/closed control. No explicit legacy field handler located in examined FTS steam parser. |

The guide's **VacuumBrakesSmallEjectorPowerRating** describes achievable train-pipe vacuum increase at full boiler pressure in inHg/min; **VacuumBrakesMinBoilerPressureMaxVacuum** gives boiler pressure needed to reach maximum vacuum; and **VacuumBrakesSmallEjectorUsageRate** / **VacuumBrakesLargeEjectorUsageRate** give steam use in lb/h. The latter two are read by FTS with mass-rate, pounds/hour defaults and converted internally to lb/s. Keep them in the locomotive `Engine` brake/steam boundary: ejector consumption couples the boiler to vacuum brake operation, but it is not a wagon brake-pipe parameter. The guide's small/large ejector rate wording and capacity are not evidence of equivalent flow under all controls.

The community `310/310.eng` includes `InjectorSizes ( 11mm 12mm )`, `InjectorTypes ( 0 1 ... )`, both three-value injector limits, `ExhaustLimit ( 32500lb/h )`, `SafetyValvesSteamUsage ( 8000lb/h )`, `PrimingFactor`, `SteamMinPrimingLevel`, `BlastExponent`, `CylinderCocksPowerEfficiency`, and small/large ejector steam rates. This is evidence of serialized coexistence, not proof every token is consumed or that all suffixes were accepted by MSTS. In the examined FTS steam-parser search, only the two `VacuumBrakes...EjectorUsageRate` records have explicit scalar handlers among the listed legacy entries; several other values are retained by the general STF skip/unknown-field path rather than mapped to equivalent runtime properties.

FTS does parse separate controller declarations such as `Injector1Water`, `Injector2Water`, `Injector1Steam`, `Injector2Steam`, `CylinderCocks`, `SmallEjector`, and `LargeEjector`. They declare controls and their ranges/defaults, not injector sizes, steam consumption, priming thresholds, or valve flow curves. The OR manual's `ORTSInjectorTypes` and `ORTSInjectorSize` are newer, explicitly scoped extensions; modern automatic injector calculations must not be used to overwrite the historical fields.

### Steam implementation and extension boundaries

TSRE5 independently recognizes the steam engine type in the examined `Eng.cpp`, but no boiler/cylinder/control model was found there. Its broad vehicle reader is not an independent thermodynamic solver. The preserved guide plus observed community content corroborate much more legacy vocabulary than that editor exposes.

Public OR documentation describes a heat/evaporation/work model using grate and evaporation areas, fuel properties, cylinder characteristics, and automatic or manual firing. FTS has corresponding derived parameters including `ORTSGrateArea`, `ORTSEvaporationArea`, `ORTSBoilerEvaporationRate`, tabular `ORTSBoilerEfficiency`, and cylinder-event/pressure curves. They are not aliases for `BoilerEffectivity`, `CoalBurnage`, `CylinderEffectivity`, or the legacy fixed output. Do not infer original required fields or default values from a working ORTS calibration.

Likewise, the public manual's wagon-level `ORTSTenderWagonWaterMass` / `ORTSTenderWagonCoalMass` overrides and boiler/gauge geometry extensions must be kept separate from engine-level legacy capacities. Modern simulated water level, derived ideal fire mass, pressure, and steam production are runtime state, not additional serialized records merely because similarly named properties exist.

Validate positive dimensions and capacities as physical consistency checks, compare fire and water stores without conflating them, and retain unsupported legacy tuning fields, compound suffixes, controller tuples, and unknown records. Original bare-unit handling, efficiency-factor curves, tender association, startup levels, regulator/cutoff limits, injector/priming thresholds, ejector curves, and safety-valve behavior remain unresolved; no original MSTS experiment or independent steam solver was used in this increment. See [[steam propulsion evidence|MSTS-Research-Sources#steam-propulsion-evidence]].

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

A cab-view file (`.cvf`) describes 2D panel views and their interactive/display controls. It is distinct from a 3D passenger interior shape and from ORTS's extended 3D cab support. Current evidence includes one UTF-16LE sample, a public community BNF, historical cab-art guidance, and implementation readers; it does not establish a complete original Microsoft schema.

### CVF root and view slots

The inspected 380 sample and two files from a public TGV Atlantique Open Rails pack use the `Tr_CabViewFile` root and `SIMISA@@@@@@@@@@JINX0h0t______` text signature. Each has three repeating view groups, followed by `EngineData` and `CabViewControls`; the community BNF describes this same ordering and exactly three slots. A separate parser-support fixture has one view group, but is not documented as an MSTS-tested file. FTS instead appends every encountered `CabViewFile`, `Position`, and `Direction` to separate lists. Keep the sample and BNF evidence distinct: this small comparison shows producer/fixture variation, but neither proves that every producer is limited to exactly three slots or that arbitrary root-record reordering is valid.

```text
Tr_CabViewFile (
    CabViewType ( value )
    CabViewFile ( "front.ace" )
    CabViewWindow ( x y width height )
    CabViewWindowFile ( "front-window.ace" )
    Position ( x y z )
    Direction ( x y z )
    ...additional view slots...
    EngineData ( engine-id )
    CabViewControls ( control-count ... )
)
```

This is a field inventory/example shape, not a complete normative grammar; actual slot count, optional fields, and accepted order remain open.

| Root record | Observed shape and handling |
| --- | --- |
| `CabViewType` | Scalar selector in the community BNF and sample. Its numeric values/semantics are not established here; FTS's examined `.cvf` reader ignores it. |
| `CabViewFile` | Repeated panel-image filename (`.ace` in the sample). FTS uses it to construct a panel path and derived `NIGHT` / `CABLIGHT` candidates. If the named base lacks `1024` in its stem, the reader prefers a sibling with `1024` appended when present. This is a derived lookup rule, not a serialization rule. |
| `CabViewWindow` | Four integers in the sample/BNF. The rectangle's coordinate convention and relationship to its adjacent image remain unverified; FTS's examined `.cvf` reader ignores it. |
| `CabViewWindowFile` | String filename, separate from `CabViewFile` in both sample and BNF. Do not collapse to an alias based on one sample where both names happen to match; FTS ignores this field. |
| `Position` / `Direction` | Three numeric components in the sample; BNF describes float triples with an optional fourth position value. FTS reads each as a vector and pairs by list index; no unit suffix is consumed. The source unit/axis contract remains unresolved. |
| `EngineData` | String-like value in the BNF/sample, following the view slots. Its exact key/relationship is not established; FTS ignores it. |
| `CabViewControls` | Count followed by typed child blocks. See the next section. |

FTS iterates the `Position` list and constructs camera points from matching `Direction[i]`. If the direction list is shorter, it warns and stops; extra direction entries beyond the position list are not visited. The first direction's Y component also participates in its front/rear classification. That is implementation behavior, not evidence that `CabViewType` means the same thing or that original MSTS used this rule. Keep unmatched entries and raw values when preserving a file.

The community BNF identifies the file header as `.cvf`, `h`, version `0`. This and the single sample's `JINX0h0t` signature are evidence of an observed text envelope, not an exhaustive encoding rule.

### Cab-view control collections

`CabViewControls` in the sample declares `25`, followed by exactly 25 top-level control blocks: one `Firebox`, ten `Lever`, five `TwoState`, six `Dial`, and three `Gauge`. This corroborates that the collection count refers to control records in that example. Preserve unknown control types, raw order, and count; do not treat a reader's warning or count tolerance as original MSTS acceptance.

| Control family | Typical records / role |
| --- | --- |
| `Dial` | Analog needle with `Type`, pixel `Position`, `Graphic`, `ScaleRange`, `ScalePos`, `Pivot`, `DirIncrease`, and optional `Units`/`Style`. |
| `Gauge` | Filled/area display with `Area`, `ZeroPos`, `Orientation`, `ScaleRange`, colours and optional unit metadata. |
| `Digital` | Textual/numeric display with accuracy, leading-zero, justification and colour metadata. |
| `Lever`, `TwoState`, `TriState`, `CombinedControl` | Frame-based interactive or state display with a control `Type`, bounds, `NumFrames`, style and controller/display metadata. |
| `MultiStateDisplay` | Graphic/state collection with `States` and nested state/style/switch-value records. |
| `Firebox`, `CabSignalDisplay`, `DigitalClock` | Specialized displays with type-specific fields; not generic gauge records. |

The public community BNF lists these eleven families. FTS also handles `MultiState` and additional derived forms, including `ScreenDisplay`, `ORTSAnimatedDisplay`, and `DialClock` (expanded internally to separate clock dials). These later or reader-specific forms must not be silently assigned original-era status.

Common control data include:

- `Type` (often two strings in BNF/sample, e.g. a measured quantity and display/control kind); the second value's independent semantics are not resolved.
- `Position ( x y width height )`, an integer display rectangle in the panel's pixel layout, distinct from root camera `Position ( x y z )`.
- `Graphic` resource, usually a control `.ace`; specialized controls may add resources such as `FuelCoal`.
- `ScaleRange`, unit/style, mouse interaction, animation frames, positions, values, angles, colours, IDs and display selectors. Interpret these by control family rather than as a universal record set.

### Per-family records in the community BNF

The following is a compact restatement of the field sequences in the cited community BNF, not a claim that every field is mandatory in MSTS or that the BNF is complete. Fields in brackets are optional in that grammar; implementations and observed content can differ.

| BNF family | BNF-listed records | Limits of the evidence |
| --- | --- | --- |
| `Dial` | `Type`, `Position`, `Graphic`, `Style`, `ScaleRange`, `ScalePos`, `Units`, `Pivot`, `DirIncrease` | BNF calls `ScalePos` and `Pivot` unsigned integers; FTS reads them as floating-point values. Units, angle convention, and pivot coordinate frame are unresolved. |
| `Gauge` | `Type`, `Position`, `Area`, `Graphic`, `Style`, `ScaleRange`, `ZeroPos`, positive/negative colour records, `Orientation`, `DirIncrease`, `Units` | `Area` and `Position` are four-value rectangles in the BNF; their exact geometric relationship is unknown. FTS uses integer pixels for both. |
| `Digital` | `Type`, `Position`, `ScaleRange`, `Accuracy`, `AccuracySwitch`, `LeadingZeros`, `Justification`, positive/negative/decrease colour records, `Units` | Numeric formatting meanings and enum domains are not independently established. |
| `Lever` | `Type`, `Position`, optional `Graphic`, `Style`, `MouseControl`, `NumFrames`, `NumPositions`, `NumValues`, `Orientation`, `DirIncrease`, `ScaleRange` | BNF does not define cardinality relationships among the frame, position, and value counts, nor the index bases or interpolation rules. |
| `CombinedControl` | `Type`, `Position`, `Graphic`, `Style`, `MouseControl`, `NumFrames`, `NumPositions`, `NumValues`, `Orientation`, `DirIncrease` | BNF lists `Graphic` as present but does not define the count relationships or interaction semantics. |
| `TwoState`, `TriState` | `Type`, `Position`, `Graphic`, `NumFrames`, `Style`, `MouseControl`, `Orientation`, `DirIncrease` | The BNF does not state whether state-to-frame mapping is zero- or one-based or what all styles mean. |
| `CabSignalDisplay` | `Type`, `Position`, `Graphic` | FTS supplies 8 frames arranged 4×2 as defaults when parsing this family; that is not evidence for an original MSTS default. |
| `MultiStateDisplay` | `Type`, `Position`, `Graphic`, `States` | `States` carries frame-grid dimensions and nested states with `Style` and `SwitchVal`; the BNF does not define how a switch value selects a frame. |
| `Firebox` | `Type`, `Position`, `Graphic`, `FuelCoal` | The role and resource semantics of `FuelCoal` need broader content evidence. |
| `DigitalClock` | `Type`, `Position`, `Style`, `Accuracy`, `ControlColour` | This family appears in the BNF, but its formatting and colour behavior are unspecified there. |

The BNF's shared shape declarations say `Position` is three floats with an optional fourth integer, `Area` is four unsigned integers, and `NumFrames` is three unsigned integers. The community sample's control `Position` rectangles and FTS's control reader instead use four integers; preserve this grammar/sample/reader discrepancy pending more content evidence. The BNF's `NumPositions` and `NumValues` are declared-count-plus-list forms; their associated values are integers and floats respectively. `States` is a frame-count/grid tuple followed by nested `State` blocks. These are grammar-level shapes only: do not infer equality constraints, frame indexing, or acceptance rules that the BNF does not state.

For color records, the BNF describes `ControlColour` as three unsigned integers, and colour collections as a declared count followed by colour records; positive/negative collections may also contain `SwitchVal`/colour pairs. `DecreaseColour` has a leading integer and may contain a nested `ControlColour`. FTS normalizes each RGB component by 255 and retains a trigger value in its model, but neither this conversion nor the runtime meaning of thresholds is independently confirmed as original MSTS behavior.

The FTS discrete-control reader explicitly accepts `NumValues` before or after `NumPositions` and contains repairs for absent, sparse, or inconsistent frame/value/position data. It also notes differing producer examples. Record those as compatibility behavior; for preservation, retain original ordering, declared counts, and raw lists rather than applying such repairs during round-trip serialization.

Open Rails documents `ScreenDisplay` and `ORTS_...` control types as 2D-cab enhancements, including its ETCS screen example. These extensions are distinct from the eleven families in the community BNF and should be identified by their token/type names, not merged into the legacy family grammar. See the [Open Rails cab manual](https://open-rails.readthedocs.io/en/1.5.1/cabs.html#etcs-circular-speed-gauge).

The `How to Make Cab Bitmaps 1.01` note says cab artwork is placed at the top-left of a larger canvas, names 640×480 and 1024×768 panel resolutions, and describes frame sheets ordered left-to-right then top-to-bottom. It says animated controls generally need an even frame count except needles. Treat these as authoring guidance, not a sufficient definition of `CabViewWindow`, `NumFrames` or every reader's behavior. FTS reads frame count and grid dimensions for framed controls but its code comments document tolerance for mismatches among frame, position and value counts; that leniency is not a source validity rule.

### Cab assets and related views

`CabViewFile` panel images and control `Graphic` images have separate roles. The community note describes transparency/alpha use for seeing through the panel and conversion to ACE textures. Preserve filenames and candidate paths; do not fold generated night/light variants into the serialized record list.

The vehicle's `Engine/CabView` reference points to a `.cvf` under the vehicle's `CABVIEW/` context in the examined FTS loader. FTS also probes a sibling `<stem>_rv.cvf` for a rear cab; this fallback is implementation-derived and not a proven original rule. `Inside ( PassengerCabinFile ... )` is a separate 3D passenger-view asset: the preserved passenger-view note locates camera placement/orientation in the `.wag`, not the 2D panel `.cvf`. Neither mechanism should be substituted for the other.

FTS/Open Rails 3D-cab support also loads an extended CVF alongside a cab shape; it is a distinct runtime path and does not make every 2D `.cvf` a 3D-cab definition.

For field inventory and evidence limits, see [[cab-view schema evidence|MSTS-Research-Sources#cab-view-schema-evidence]].

### Passenger interiors and 3D driver cabs

These are separate content paths, even though both can involve a 3D shape and a camera viewpoint:

| View | File/record path | What the evidence supports |
| --- | --- | --- |
| 2D driver cab | `.eng` `Engine/CabView` reference to a `.cvf` in `CABVIEW/`; panel and control artwork are separate image resources | The `.cvf` stores view/camera entries and control declarations. The examined FTS loader tries a sibling `_rv.cvf` for a second view; this is derived lookup behavior, not an MSTS guarantee. |
| Passenger/interior view | `.wag` `Inside` block, including `PassengerCabinFile` and `PassengerCabinHeadPos`; optional `RotationLimit`, `StartDirection`, and sound | The preserved passenger-view authoring note describes a 3D passenger shape with camera placement in the `.wag`. FTS parses each `Inside` block into passenger-viewpoint state. It is not the driver's `.cvf` cab. |
| Extended 3D driver cab | Open Rails `.eng`/common `Wagon` `ORTS3DCab` block, with `ORTS3DCabFile`, `ORTS3DCabHeadPos`, and optional orientation/rotation records; shape and related resources conventionally under `CABVIEW3D/` | Open Rails documentation describes an `.s` cab shape, associated textures, and a same-basename `.cvf`; if that CVF is absent, it falls back to the 2D cab's CVF. The CVF provides instrument definitions that are matched to named parts in the shape; repeated instruments are distinguished by their order. This is an Open Rails extension, not a base MSTS schema. |

FTS's examined 3D-cab loader searches for the shape in `CABVIEW3D/`, first looks for a same-stem `.cvf` there, then tries the vehicle's declared cab-view basename in `CABVIEW3D/`, and finally in `CABVIEW/`. It builds the 3D view only when the shape and a usable CVF are found. These are FTS resolution steps; they should not be generalized to original MSTS. The FTS parser reads `ORTS3DCabHeadPos` with its distance category and reads `RotationLimit`/`StartDirection` as unitted vectors, but this does not establish source-unit or axis conventions for the original formats.

The TGV Atlantique pack's public files illustrate why the paths must remain distinct: its 2D cab CVFs are stored in `CABVIEW/`, while the locomotive folder also contains `CABVIEW3D/` shape and instrument resources. The pack README identifies it as Open Rails rolling stock. That is evidence of a real community package layout, not evidence that the layout or `ORTS3DCab` records belong to original MSTS.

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
- Preserve separate root `CabViewFile`, `CabViewWindow`, and `CabViewWindowFile` entries; distinguish camera triples from control pixel rectangles.
- Retain the declared `CabViewControls` count, child types/order, per-family animation lists, and unknown control records.
- Keep reusable vehicle definitions separate from consist orientation/load state and activity objects.
- Apply a vehicle-type profile before interpreting engine, wagon, EOT, or control-specific records.
- Preserve ordered couplings, both spring-stage values, unused buffer blocks, unknown equipment strings, and repeated force records.
- Validate system/equipment compatibility and force units separately; do not promote runtime clamps, aliases, or fallbacks to original file constraints.
- Select pressure/rate units by owner and brake system; distinguish reservoir volumes, ratios, controller positions, and force-reference pressures.
- Preserve brake-system/parameter order and controller notch counts/functions, and flag unprefixed extensions without assuming every legacy-looking name is original MSTS.

## Open questions

- Complete requiredness, original record-order tolerances, multi-definition handling, and encoding variants beyond the documented sibling-block outline.
- Catalog parameter units, defaults, ranges, and engine/wagon subtype differences from original content.
- Confirm `.cvf` viewpoint, lighting, control, and 3D-cab grammars against original cab files.
- Determine cab lookup and fallback behavior for multiple cab views and missing files.
- Establish the semantics/indexing of `CabViewType`, view slots, `CabViewWindow`/`CabViewWindowFile`, `EngineData`, and the second `Type` string; compare non-UTF-16 and rear-cab variants.
- Confirm the community-BNF per-control field lists, colour/state subgrammars, and FTS's compatibility repairs against more observed `.cvf` files; establish original frame/index and unit semantics.
- Establish freight-animation/load matching rules and the boundary between `.wag` definitions and `.con` load state.
- Confirm EOT and control-vehicle semantics in MSTS and the Route Editor.
- Separate original records from Open Rails extensions and runtime-generated defaults.
- Confirm original bare-mass/alternative-suffix handling, inertia variants/defaults, and centre-of-gravity ranges without copying modern clamps into the source schema.
- Resolve original spring damping/stiffness unit wording, buffer consumption, coupling end assignment/type enforcement, brake vocabulary variants, and duplicate equipment/force behavior.
- Confirm original pneumatic defaults, pressure-reference conventions, volume/ratio precedence, and whether compressor, leak, ejector, and pipe-propagation behavior matches the derived FTS/Open Rails models; establish original `Notch` function acceptance and semantics beyond profile-specific community examples.

## Sources

- FTS [`EngineFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/EngineFile.cs), [`CabViewFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/CabViewFile.cs), and MSTS model code: derived vehicle and cab parsing.
- Open Rails format code in the [`Orts.Formats.Msts`](https://github.com/openrails/openrails/tree/master/Source/Orts.Formats.Msts) source tree: derived compatibility behavior.
- TSRE5 vehicle and cab editor structures in the [TSRE5 repository](https://github.com/GokuMK/TSRE5): independent editor evidence.
- `*.eng and .wag file reference guide`, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: preserved parameter and unit reference with unverified publisher provenance.
- Recovered `Eng_and_wag_file_reference_guidev2.doc`, introduction and parameter entries **Wagon name**, **Type**, **WagonShape**, **Size**, **CentreOfGravity**, **Mass**, **InertiaTensor**, **Sound**, and **CabView**, inspected read-only 25 October 2026. Section/entry references are used rather than unstable Word pagination; publisher remains unverified.
- FTS [`MSTSWagon.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/MSTSWagon.cs), `LoadFromWagFile` / `Parse`, and [`STFReader.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Parsers/STFReader.cs), mass/distance suffix conversion: actual physical readers and normalization. TSRE5 [`Eng.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Eng.cpp), `load`: independent block dispatch, identity, shape, size, and mass parsing.
- Open Rails [Physics manual](https://open-rails.readthedocs.io/en/latest/physics.html), **Wind Resistance**, accessed 25 October 2026: derived use of `Size` width/height, not an original MSTS physical specification.
- Recovered guide entries **Coupling**, **Buffers**, **BrakeEquipmentType**, **BrakeSystemType**, **MaxBrakeForce**, and **MaxHandbrakeForce**, inspected read-only 25 October 2026; FTS `MSTSWagon.Parse`, [`Coupler.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/Coupler.cs), and [`MSTSBrakeSystem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/SubSystems/Brakes/MSTS/MSTSBrakeSystem.cs), `Create`; TSRE5 `Eng::load`: historical semantics, partial independent reader support, and derived consumption boundaries.
- Open Rails [Physics manual](https://open-rails.readthedocs.io/en/latest/physics.html), **Coupler Slack** and **Open Rails Braking**, accessed 25 October 2026: published compatibility claims and explicitly derived brake model. Sample hashes are recorded in the [[source register|MSTS-Research-Sources#vehicle-physical-schema-evidence]].
- Recovered guide entries **EmergencyResVolumeMultiplier**, **TripleValveRatio**, **MaxReleaseRate**, **MaxApplicationRate**, **MaxAuxilaryChargingRate**, **EmergencyResCapacity**, **EmergencyResChargingRate**, **BrakeCylinderPressureForMaxBrakeBrakeForce**, controller pressure/rate entries, and **VarControl**; FTS [`AirSinglePipe.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/SubSystems/Brakes/MSTS/AirSinglePipe.cs), [`VacuumSinglePipe.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/SubSystems/Brakes/MSTS/VacuumSinglePipe.cs), and [`ScriptedBrakeController.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/SubSystems/Controllers/ScriptedBrakeController.cs), `Parse`, with [`MSTSLocomotive.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/RollingStocks/MSTSLocomotive.cs), controller dispatch; OR manual **Native Open Rails Braking Parameters** and **Open Rails Braking**, accessed 25 October 2026. Evidence limits are recorded in the source register.
- [[consist files (`.con`)|MSTS-Consist-Files]] and [[service files (`.srv`)|MSTS-Service-Files]]: composition and operations contracts.
