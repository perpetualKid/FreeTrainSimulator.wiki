# Consist files (`.con`)

An MSTS consist file defines an ordered train formation. It selects engine, wagon, and end-of-train vehicle files, records each vehicle's position and orientation, and can carry load or editor metadata. Consists normally reside in `TRAINS/CONSISTS/` and are referenced by services, activities, and traffic definitions.

A consist assembles reusable vehicle definitions; it does not contain the complete engine or wagon physics schema. The structure below is reconstructed from FTS/Open Rails format code and independent TSRE5 editor support, with the preserved `.eng`/`.wag` reference guide supplying community and primary-era context whose publisher provenance remains unverified.

**On this page**

- **Structure:** [Serialization](#serialization) · [Train configuration](#train-configuration) · [Vehicle entries](#vehicle-entries)
- **Integration:** [Cross-file references](#cross-file-references) · [Load data](#load-data)
- **Preservation:** [Validation](#validation-checklist) · [Open questions](#open-questions) · [Sources](#sources)

## Serialization

A consist uses Kuju/SIMISA structured serialization. A simplified outline is:

```text
SIMISA...consist-signature...

Train (
    TrainCfg ( "configuration-id"
        Name ( consist-name )
        Serial ( serial-value )
        MaxVelocity ( maximum-speed acceleration-factor )
        NextWagonUID ( next-uid )
        Durability ( value )
        ... optional metadata and extension records ...
        Wagon (
            Flip ( )
            WagonData ( vehicle-name folder )
            UiD ( local-vehicle-uid )
            ...
        )
        Engine (
            Flip ( )
            EngineData ( vehicle-name folder )
            UiD ( local-vehicle-uid )
            ...
        )
        ... producer-specific extension entries ...
    )
)
```

The outline is illustrative, not a complete valid file. Detect the actual envelope and encoding from bytes. Preserve vehicle order, UID values, unknown records, repeated records, and raw numeric tokens.

## Train configuration

`TrainCfg` carries consist metadata and the ordered vehicle collection.

| Record | Working interpretation | Evidence status |
| --- | --- | --- |
| `Name` | Consist display or reference name | FTS/Open Rails and TSRE5 evidence. |
| `Serial` | Serialized revision/serial value | Do not assume a format-version selector; exact original semantics remain open. |
| `MaxVelocity` | Two numeric values, commonly maximum speed and an acceleration-related factor | Corroborated by implementations; units, defaults, and calculation remain implementation-derived. |
| `NextWagonUID` | Next UID allocated by an editor when adding a vehicle | Editor/serialization evidence; exact uniqueness scope remains open. |
| `Durability` | Consist durability or wear value | Parsed by implementations; original semantics and scale are unresolved. |
| `ORTSTrainControlSystemParameters` | Train control-system parameter filename | Extension token recognized by the examined FTS reader; not evidence of original MSTS support. |
| `Wagon`, `Engine`, extension entries such as `ORTSEOT` | Ordered vehicle entries | Preserve source order rather than sorting by UID. End-of-train extensions are not established as original MSTS grammar. |

The exact root token spelling and whether all metadata records are required vary across producers. A preservation reader should retain an unknown root or child record rather than silently dropping it.

## Vehicle entries

Each entry identifies a reusable vehicle definition through a folder and vehicle name. The file extension is normally implied by the entry type and the referenced file's content.

| Entry or child | Working interpretation |
| --- | --- |
| `Wagon` | Wagon vehicle entry. |
| `Engine` | Engine vehicle entry, including powered vehicles and control vehicles where supported. |
| `ORTSEOT` | Open Rails/FTS extension entry for an end-of-train device, using `EOTData`; not established as original MSTS support. |
| `UiD ( integer )` | Child record carrying the consist-local vehicle identifier, not a positional header value. Do not assume it equals the position in the file. |
| `Flip ( )` | Optional empty presence marker for source reversal. FTS and TSRE5 corroborate the empty body; absent is the other source state. Do not write an invented Boolean payload. |
| `WagonData` / `EngineData` | Two strings: vehicle basename first, trainset folder second, selecting `.wag` / `.eng`. |

A vehicle entry may contain additional records such as load-state data. The referenced vehicle file remains authoritative for physical properties, shape references, sounds, and cab configuration.

## Cross-file references

Composite vehicle names, implied extensions, owning folders, and resolution states follow [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

```mermaid
flowchart LR
    SRV[service.srv] -->|Train_Config| CON[consist.con]
    ACT[activity.act] -->|service reference| SRV
    ACT -->|embedded Train_Config| CFG[embedded TrainCfg]
    TRF[traffic.trf] -->|service reference| SRV
    CON -->|Engine entry| ENG[vehicle.eng]
    CON -->|Wagon entry| WAG[vehicle.wag]
    CON -->|ORTSEOT extension| EOT[end-of-train vehicle]
    CFG -->|vehicle entries| ENG
    CFG -->|vehicle entries| WAG
    ENG -->|CabViewFile| CVF[cabview.cvf]
```

Services reference external consists by filename stem. Activity loose consists instead embed `Train_Config ( TrainCfg ( ... ) )`; that block is not an external `.con` reference. Both forms resolve vehicles into the shared `TRAINS/TRAINSET/<folder>/` tree. See [[activity objects and loose consists|MSTS-Activity-Files#activity-objects-and-loose-consists]] for parent IDs, placement, and source-versus-runtime orientation. Case handling, extension inference, alternate vehicle locations, and missing-vehicle behavior must be tested per producer. Preserve the serialized folder and basename independently from the resolved path.

A consist-local vehicle UID, formation position, and vehicle filename are separate identities. See [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]] for the shared rules on ordered collections, filename lookup, local identity domains, ambiguity, and unresolved targets.

## Load data

Freight and other loadable vehicles can carry optional load-state or load-animation records in the consist. The examined implementations expose load data associated with vehicle entries, but the exact matching algorithm, whether matching is by UID or vehicle name, and the relationship to `FreightAnimations` in the `.wag` file remain unresolved.

Do not discard a load record because its animation or vehicle cannot currently be resolved. Keep its original values and associate it with the containing vehicle entry using an explicit, producer-aware model.

## Implementation differences

FTS and Open Rails share the MSTS parser lineage. TSRE5 independently edits consists and vehicle entries, corroborating the broad ordered-formation model. Numeric precision, defaults, EOT handling, load-data matching, and error behavior can differ.

The preserved `.eng`/`.wag` reference guide is useful for vehicle terminology and parameter relationships, but it is not treated as a complete consist specification. Open Rails and FTS support additional compatibility fields that must remain distinct from original MSTS claims.

## Validation checklist

- Detect the SIMISA envelope and encoding before parsing.
- Validate the root and preserve serial/version metadata.
- Preserve vehicle order, duplicate or unusual UIDs, orientation values, and unknown child records.
- Check `NextWagonUID` without renumbering existing entries automatically.
- Resolve each folder/name pair to the intended `.eng`, `.wag`, or EOT definition while retaining the raw reference.
- Validate optional load data without assuming a UID/name matching rule.
- Keep consist formation separate from service timetable, activity events, and vehicle physics.

## Open questions

- Confirm the complete original `Train`/`TrainCfg` grammar, required records, and record ordering.
- Establish the exact `MaxVelocity` values, units, defaults, and acceleration calculation.
- Determine UID scope, zero/one-based conventions, and editor reuse behavior.
- Document original `Durability` and load metadata; keep train-control-system and end-of-train extensions separate from original-content claims.
- Confirm extension inference and behavior for missing or duplicate vehicle definitions.
- Test whether flipped vehicles affect coupling, cab selection, sounds, and physics in MSTS or the Route Editor.

## Sources

- FTS [`ConsistFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/ConsistFile.cs) and [`TrainCar.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrainCar.cs): derived consist and vehicle-entry parsing.
- Open Rails consist and vehicle format code in the [`Orts.Formats.Msts`](https://github.com/openrails/openrails/tree/master/Source/Orts.Formats.Msts) source tree: derived compatibility behavior.
- TSRE5 consist and vehicle editor structures in the [TSRE5 repository](https://github.com/GokuMK/TSRE5): independent editor evidence.
- TSRE5 [`Consist.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Consist.cpp), `save(QString, QTextStream*)`, compared with FTS `TrainSet` / `Wagon` and the read-only SCE activity sample, inspected 25 October 2026: positional `TrainCfg` identifier, child `UiD`, empty `Flip`, basename/folder order, and embedded formations. Sample identity and provenance limits are in the [[activity placement source register|MSTS-Research-Sources#activity-placement-and-override-evidence]].
- `*.eng and .wag file reference guide`, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: community/primary-era vehicle documentation with unverified publisher provenance.
- [[Activity files (`.act`)|MSTS-Activity-Files]], [[service files (`.srv`)|MSTS-Service-Files]], and [[traffic files (`.trf`)|MSTS-Traffic-Files]]: consuming operations contracts.
