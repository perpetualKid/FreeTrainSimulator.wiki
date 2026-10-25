# MSTS pickup authoring and configuration

Pickups connect a refuelling shape, a Route Editor catalog entry, a placed world object, and a TDB item. Unlike hazards, the examined authoring material does not establish a separate pickup-definition file or a `pickup.dat` catalog. This page owns the authoring contract and configuration boundaries; the [[world schema|MSTS-World-Files#pickup-objects]] and [[track database|MSTS-Track-Database]] retain their serialized record definitions.

**On this page**

- **Authoring:** [Resource and state layers](#resource-and-state-layers) · [Shape convention](#shape-convention) · [Catalog selectors](#catalog-selectors)
- **Configuration:** [Placed configuration and current content](#placed-configuration-and-current-content) · [Validation and open questions](#validation-and-open-questions)
- **Evidence:** [Sources](#sources)

## Resource and state layers

| Layer | Owned data |
| --- | --- |
| Shape `.s` | Geometry, hierarchy, pivot placement, and refuelling animation. |
| Route `.ref` `Pickup` entry | Shape reference, selector grouping, description, and symbolic `PickupType`. |
| World `Pickup` | Transform, numeric pickup category/options, speed range, animation parameters, capacity/feed rate, and TDB link. |
| TDB `PickupItem` | Track location and, in implementations that retain it, `PickupTrItemData` current content and flags. |
| Runtime/vehicle | Compatibility, transfer progress, and vehicle supply state; these are not identical to world capacity. |

Catalog selectors, numeric world categories, and TDB flags are different [[symbolic domains|MSTS-Flags-Selectors-and-Enumerations]]. Do not merge them because they all concern the same pickup.

## Shape convention

The primary-era *How to Make a Pickup Object* note describes refuelling locomotives with coal, water, and diesel. Its water-column example establishes these model-authoring names:

- `BASE`: the main parent object.
- `ARM`: the animated arm.

The illustrated arm rotates outward and returns to its original pose. The note recommends as few key frames as practical and places the main parent pivot at ground level beneath the arm's operating/hose position. That placement is an interaction convention, not merely the visual centre of the mesh.

The note extends the principle to other animated refuelling objects. It does not establish that every accepted pickup shape must contain a rotating water-column arm, nor does it document animation parameter units. The extracted illustrations were not used to derive additional dimensions or axis rules.

See [[shape files|MSTS-Shape-Files]] for hierarchy and animation representation. Keep the shape's authored motion separate from the world object's animation controls.

## Catalog selectors

The primary-era `.ref` note describes entries of this form:

```text
Pickup (
    Class ( "Refuelling" )
    Description ( "Example water pickup" )
    FileName ( example-water.s )
    PickupType ( _FUEL_WATER_ )
)
```

The quoted names and filename above are illustrative. The note lists `_FUEL_DIESEL_`, `_FUEL_COAL_`, and `_FUEL_WATER_`; its prose and example differ on trailing underscores for two labels. See the [[reference-file source conflict|MSTS-Reference-Files#object-types]] rather than assuming every spelling is accepted.

The FTS `PickupType` enum assigns water 5, coal 6, and diesel 7. That is implementation evidence for numeric categories, not proof of the original Route Editor's symbolic-to-numeric mapping. The same enum has freight entries and later categories with Open Rails provenance comments; do not present its entire current inventory as an original MSTS authoring vocabulary.

TSRE5's `.ref` reader does not retain `PickupType`, even though its placed-object editor supports numeric pickup configuration. A `.ref` round trip through that reader can therefore lose the authoring selector.

## Placed configuration and current content

The canonical [[world pickup grammar|MSTS-World-Files#pickup-objects]] has four two-value records:

| Record | Interpretation and evidence boundary |
| --- | --- |
| `SpeedRange` | Minimum/maximum train speed. The derived runtime interprets values as metres per second; the dedicated pickup note does not confirm those units. |
| `PickupType` | Numeric category plus an option value. TSRE5 treats option 1 as infinite supply; Open Rails discards the second value as unresolved. |
| `PickupAnimData` | Two animation controls. Option/rate/duration terminology differs by implementation; the primary note does not resolve it. |
| `PickupCapacity` | Capacity plus feed rate. Open Rails converts pounds and pounds per second into internal kilograms and kilograms per second. TSRE5 exposes the raw values; original MSTS units remain unconfirmed here. |

The normal world link selects database 0 and a TDB `PickupItem`. TSRE5 edits current content through the first `PickupTrItemData` value rather than by modifying world capacity. Configured capacity, current facility quantity, and current vehicle quantity are three distinct states.

The examined FTS imported track-item model omits the pickup-specific payload retained by Open Rails/TSRE5. A successful load by one implementation consequently does not prove that it preserves every configuration or state field.

## Validation and open questions

1. Validate the `.ref` resource as a shape, unlike a hazard entry's definition-file resource.
2. Inspect the hierarchy and pivot under the documented animated-pickup profile; diagnose deviations rather than renaming shape nodes automatically.
3. Preserve the catalog symbol, numeric category, option, animation pair, and TDB flags independently.
4. Retain every world link and resolve its selector and expected item type. Ordinary one-link authoring behavior is not a reason to truncate repeated records.
5. Compare capacity, feed rate, and current content only after stating their units and provenance. Do not force current content to equal capacity.
6. Keep absent values distinct from explicit zero and editor-generated defaults. See [[numeric values|MSTS-Units-and-Numeric-Values]].

Remaining questions include original symbolic-to-numeric conversion, capacity/rate units, animation controls, finite-supply behavior, shape-name tolerance, and interaction with vehicle intake points. These require further documentation, observed variants, or controlled experiments; no original-runtime test result is claimed.

## Sources

- *How to Make a Pickup Object*, primary-era authoring note: opening refuelling description, water-column hierarchy/pivot discussion, and concluding generalization. Publisher and distribution provenance remain unverified.
- *How to write a .ref file*, **Pickup** discussion and example; identities for both notes are in the [[research source register|MSTS-Research-Sources]].
- FTS [`Enums.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Common/Enums.cs) (`PickupType`), [`World.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/World.cs), and [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs).
- Open Rails [`WorldFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/WorldFile.cs), derived parser evidence for world records and conversions.
- TSRE5 [`PickupObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/PickupObj.cpp), [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp), and [`Ref.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Ref.cpp), independent editor evidence for configuration, current content, and catalog losses.
