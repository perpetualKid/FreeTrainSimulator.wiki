# MSTS hazard configuration (`.haz`)

Hazard definitions describe animated trackside scenery that reacts to approaching trains. They are separate from the [[placed world `Hazard` object|MSTS-World-Files#hazard-objects]] and its linked TDB `HazzardItem`. The primary-era authoring note describes hazards as scenery, not gameplay obstacles or collision rules.

**On this page**

- **Schema:** [Location and resource chain](#location-and-resource-chain) · [Definition grammar](#definition-grammar)
- **Behavior:** [Animation and movement](#animation-and-movement) · [Implementation boundaries](#implementation-boundaries)
- **Preservation:** [Validation and open questions](#validation-and-open-questions) · [Sources](#sources)

## Location and resource chain

The FTS/Open Rails loader resolves the world object's filename relative to the route root. Its content checker recognizes the `.haz` extension. This is implementation evidence for the usual layout, not a rule that every producer must use that suffix:

```text
ROUTES/<route>/<hazard-definition>.haz
ROUTES/<route>/SHAPES/<animated-shape>.s
```

The resource chain is:

1. A `.ref` `Hazard` entry names the hazard definition.
2. A placed world `Hazard.FileName` names that definition, not its shape.
3. The definition's own `FileName` names the animated shape.
4. Optional `Workers` names an alternative shape.
5. The world `TrItemId` selects a TDB `HazzardItem` for track location.

Identically spelled `FileName` records therefore have different owning contexts and target types. See [[reference files|MSTS-Reference-Files#object-types]] and [[names and resource lookup|MSTS-Names-and-Resource-Lookup]].

## Definition grammar

The primary-era note and FTS/Open Rails parser agree on this structured-text body:

```text
Tr_Worldfile (
    FileName ( animated-shape.s )
    Workers ( alternative-shape.s )
    Distance ( escape-distance )
    Speed ( escape-speed )
    Idle_Key ( start-key end-key )
    Idle_Key2 ( start-key end-key )
    Surprise_Key_Left ( start-key end-key )
    Surprise_Key_Right ( start-key end-key )
    Success_Scarper_Key ( start-key end-key )
)
```

`Workers` is optional. The note states that all other listed records are compulsory. The examined derived parser enforces only `FileName` explicitly; that weaker acceptance does not replace the documented authoring contract.

Despite the `Tr_Worldfile` root spelling, this is not a tile `.w` file: it contains behavior and resource records rather than placed world objects. The enclosing serialization belongs to the [[Kuju format family|MSTS-Kuju-Format]]; the note does not establish an exact SIMISA signature or encoding variant for this definition.

| Record | Documented meaning |
| --- | --- |
| `FileName` | Animated shape for the ordinary hazard. |
| `Workers` | Optional alternative shape used inside a temporary reduced-speed zone. |
| `Distance` | Distance moved when the hazard escapes. The note does not explicitly label this field's unit. |
| `Speed` | Escape movement speed, explicitly metres per second. |
| `Idle_Key`, `Idle_Key2` | Two animation-key ranges interspersed randomly while idle. |
| `Surprise_Key_Left`, `Surprise_Key_Right` | Animation-key ranges for surprise from the corresponding side. |
| `Success_Scarper_Key` | Animation-key range used for escape. |

## Animation and movement

The note's **Animation keys** section defines each pair as a start and end key, not a time duration. Ranges may overlap. It recommends transitions that join smoothly, with each sequence starting and ending in a compatible pose.

During escape, the documented simulator behavior translates the object along its own Z axis and keeps the pivot at ground height. The shape animation should provide the running action without baking in the same forward displacement. Otherwise animation motion and runtime movement can be applied twice.

The **Success_Scarper_Key** entry describes escape when a train is within 160 metres or its horn is sounded within 200 metres, and warns that accelerated time extends those distances. These are statements from the authoring note, not experiments reproduced by this wiki. Do not transfer those thresholds to another implementation without examining its state machine.

## Implementation boundaries

- FTS/Open Rails recognize all the listed child records and retain the key pairs as two-component numeric values. Their numeric readers request no unit conversion for `Distance`, `Speed`, or the key pairs. The explicit speed unit above comes from the note, not from the parser.
- Their `ReadFloatBlock` calls supply 10 for `Distance` and 3 for `Speed` when a present block needs a fallback. This is not evidence that an absent record acquires those values; absent records and parser fallbacks are distinct states.
- The examined FTS runtime uses separate approach/scared distances and a horn-triggered state transition. Parser agreement with the note does not imply identical animation selection or trigger behavior.
- TSRE5 independently supports the placed world's filename and TDB link, but its `HazardObj.cpp` attempts a direct shape load from that filename. That does not corroborate the definition's behavior grammar and conflicts with the definition indirection described above. Do not rewrite a `.haz` reference to `.s` just to accommodate that loader.

## Validation and open questions

Validate definition and placement separately:

1. Resolve the definition in route context, then resolve its shape references in shape context.
2. Report missing records under the note's authoring profile without silently inserting parser fallbacks.
3. Check that each animation range contains exactly two numeric values and can be compared with the referenced shape's animation keys. Preserve fractional values, reversed ranges, overlaps, and unsupported values for diagnosis.
4. Keep the optional worker shape distinct from the ordinary shape; do not infer an alternative merely from a filename.
5. Resolve the world link to `HazzardItem`, preserving its database selector and the historical misspelling.
6. Retain unknown records, repetitions, raw values, and ordering. Use the shared [[numeric-value|MSTS-Units-and-Numeric-Values]] and [[reference|MSTS-References-Collections-and-Graphs]] models.

Open questions include the exact envelope, accepted key-number forms, `Distance` unit, missing-record tolerance, worker selection in original content, and the original trigger/state behavior under acceleration. No controlled MSTS result is claimed here.

## Sources

- *How to write track hazard files*, primary-era authoring note: introduction, **Animation keys**, and the individual record entries. Publisher and distribution provenance remain unverified; document identity is in the [[research source register|MSTS-Research-Sources]].
- FTS [`HazardFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/HazardFile.cs), [`Hazard.cs` model](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Hazard.cs), [`FolderStructure.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/FolderStructure.cs), and [hazard runtime](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Simulation/World/Hazard.cs).
- Open Rails [`HazardFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/HazardFile.cs), the same derived parser lineage.
- TSRE5 [`HazardObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/HazardObj.cpp), independent placement/editor evidence, not corroboration of the complete `.haz` schema.
