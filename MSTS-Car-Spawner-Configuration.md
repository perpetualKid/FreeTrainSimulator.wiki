# MSTS car-spawner configuration (`carspawn.dat`)

Route-root `carspawn.dat` is an ordered catalog of road-traffic shapes and vehicle lengths. It is distinct from a world `CarSpawner`, which defines a placed road interval and spawn settings, and from the RDB `CarSpawnerItem` records that mark the interval endpoints.

Open Rails adds a second file with named lists. This page keeps that extension separate from the base count-led catalog.

**On this page**

- **Base file:** [Location and grammar](#location-and-grammar) · [`CarSpawnerItem`](#carspawneritem)
- **Relationships:** [World and RDB layers](#world-and-rdb-layers)
- **Extensions:** [Open Rails named lists](#open-rails-named-lists) · [Validation and preservation](#validation-and-preservation)

## Location and grammar

The base file normally resides at `ROUTES/<route>/carspawn.dat` and uses a SIMISA structured-text envelope. Its recovered body is count-led and has no named root block:

```text
base-carspawn-file = declared-item-count
                     [ IgnoreXRotation ( boolean-like-value ) ]
                     *CarSpawnerItem ( shape-file vehicle-length *unknown-value )
                     *unknown-record
```

A schematic example is:

```text
SIMISA@@@@@@@@@@JINX0t1t______

2
CarSpawnerItem ( "vehicle-a.s" 4 )
CarSpawnerItem ( "vehicle-b.s" 9 )
```

The names and values are illustrative only.

The FTS/Open Rails parser decrements the declared count for every encountered `CarSpawnerItem`, warns about missing records, and skips records beyond the declared count. It also recognizes `IgnoreXRotation`. TSRE5 reads the same item tuples and recognizes the marker but does not enforce the count in the examined loader. Preserve the declared value and every serialized record rather than reproducing either parser's loss.

The local authoring note *How to Make a Car Spawner* independently describes the first number as the total number of shape lines and recommends repeating a shape entry to make it appear more often. It describes the base file as a simple traffic-shape list but does not mention a second numeric value per entry. Three inspected catalogs do serialize a second value; the implementations interpret it as vehicle length. Keep that field in the observed grammar, but do not attribute its unit or semantics to the authoring note.

## `CarSpawnerItem`

Each item begins with two positional values:

| Position | Value | Interpretation | Evidence |
| ---: | --- | --- | --- |
| 1 | `shape-file` | Vehicle or traffic-participant shape name. | Derived and independent implementations. |
| 2 | `vehicle-length` | Distance-valued vehicle length used by the examined derived runtime. | Derived implementation. |

FTS/Open Rails resolves the shape under the route `SHAPES` directory and drops a missing shape from its in-memory list after warning. Missing assets are still serialized evidence: preservation and repair tools must keep the original item, its order, and its raw filename.

The parser applies its distance-unit handling to the second value. Original MSTS accepted suffixes, implicit unit, numeric range, and physical use still need confirmation. Retain the source token separately from any normalized length.

Catalog order is significant because the examined runtime chooses a vehicle by list index. Duplicate shapes and duplicate lengths may be intentional weighting and must not be deduplicated.

Observed local examples support the duplicate-entry authoring advice: the SCE catalog declares 20 entries and repeats eight shape names beyond their first occurrence; the tutorial-route and FCP2022 catalogs contain 3 and 16 entries respectively, each matching its declared count. Their rows all carry a second numeric value, but the sources do not confirm whether those values are metres, how MSTS uses them, or whether every producer requires them.

### `IgnoreXRotation`

Both examined implementations recognize `IgnoreXRotation`; Open Rails documentation describes it as keeping people or vehicles level instead of following road X rotation. Its occurrence in base-route files and support in original MSTS remain unresolved.

FTS/Open Rails reads it as a boolean-like block with a default-true interpretation when present, while Open Rails examples use an empty `IgnoreXRotation ( )` marker. Preserve the exact block contents and presence state rather than normalizing it to a single Boolean spelling.

## World and RDB layers

Four related layers must remain distinct:

| Layer | Data |
| --- | --- |
| Route-root `carspawn.dat` | Default ordered shape/length catalog. |
| Open Rails `OpenRails/carspawn.dat` | Additional named catalogs. |
| World `CarSpawner` | Placement, `CarFrequency`, `CarAvSpeed`, ordered endpoint links, and optional `ORTSListName`. |
| RDB `CarSpawnerItem` | Common track-item identity and location for each endpoint. |

A normal world object has two ordered `TrItemId ( 1 item-id )` links. The examined runtime treats the first as the start and the second as the destination, then follows the road graph between them. The world settings and endpoint records do not belong in `carspawn.dat`.

FTS/Open Rails and TSRE5 initialize omitted world `CarFrequency` and `CarAvSpeed` to `5` and `20`; the derived runtime interprets them as mean seconds between vehicles and average metres per second. Those are implementation defaults and units, not catalog fields or established original MSTS rules.

See [[world car spawners|MSTS-World-Files#road-car-spawner-objects]] and [[RDB car-spawner items|MSTS-Track-Database#road-car-spawner-items]].

## Open Rails named lists

Open Rails loads additional lists from `ROUTES/<route>/OpenRails/carspawn.dat`:

```text
openrails-carspawn-file = declared-list-count
                          *CarSpawnerList (
                              ListName ( name )
                              declared-item-count
                              [ IgnoreXRotation ( boolean-like-value ) ]
                              *CarSpawnerItem ( shape-file vehicle-length *unknown-value )
                              *unknown-record
                          )
```

The FTS/Open Rails parser requires `ListName` first in each `CarSpawnerList`, then delegates the remainder to the same counted-item parser used by the base list. It warns about missing lists/items and skips extras beyond each declared count. Open Rails documentation shows `IgnoreXRotation ( )` after the item count and before the items.

A world object selects a named list with:

```text
ORTSListName ( name )
```

Without that field, Open Rails uses the route-root default list. In the examined FTS/Open Rails and TSRE5 behavior, an unresolved name ultimately selects list index zero. This is extension fallback behavior, not a serialization default. Preserve absent, empty, unknown, and differently cased names separately; do not rewrite the world object to the fallback name.

`OpenRails/carspawn.dat`, `CarSpawnerList`, `ListName`, and `ORTSListName` are Open Rails extensions. They must not be presented as original MSTS grammar even though an editor may expose them beside base-route data.

## Validation and preservation

A validator can report:

1. Declared item/list counts that differ from serialized cardinality.
2. A `CarSpawnerItem` missing either positional value.
3. Missing or unresolved shape files without deleting their entries.
4. Duplicate list names and unresolved world `ORTSListName` selectors.
5. A world spawner lacking two usable RDB endpoint links.
6. Non-distance, negative, zero, or implausible length values as diagnostics whose original acceptance remains unverified.

Retain:

- each file's envelope, encoding, and exact location layer;
- every declared count separately from actual cardinality;
- list and item order, including duplicates;
- raw list names, shape names, and numeric tokens;
- `IgnoreXRotation` presence and raw block contents;
- unknown and trailing values;
- entries whose shape files are missing;
- unresolved world selectors and the distinction between absence and fallback.

Do not merge the base and named-list files, sort entries, deduplicate shapes, synthesize world defaults, or remove unused catalogs.

## Evidence and open questions

The base grammar and count diagnostics come from FTS/Open Rails [`CarSpawnerFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/CarSpawnerFile.cs) and [`CarSpawner.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/CarSpawner.cs). The extension grammar comes from [`ORCarSpawnerFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/OpenRails/Files/ORCarSpawnerFile.cs) and the [Open Rails route-feature manual](https://open-rails.readthedocs.io/en/latest/features-route.html#multiple-car-spawner-lists). TSRE5 [`CarSpawnerObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/CarSpawnerObj.cpp) independently corroborates the base tuple, marker, named-list wrapper, and world selector.

The local *How to Make a Car Spawner* note describes moving the two endpoint arrows along one road lane, traffic flowing opposite the strobing line, bends but not corners, frequency/speed editing in object properties, level-crossing use where a spawner crosses track, and the count-led catalog with duplicate shapes used for weighting. It does not specify the serialized endpoint IDs, second catalog value, units, or numeric defaults. Its identity and the inspected catalogs are recorded in [[the research source register|MSTS-Research-Sources#car-spawner-and-track-section-corpus-evidence]].

Still unresolved:

- original MSTS meaning and unit of the second item value;
- original count-mismatch, missing-shape, and duplicate-entry behavior;
- whether `IgnoreXRotation` is accepted by original MSTS or only later implementations;
- original shape lookup precedence and case handling;
- whether entry order affects selection probabilities in original MSTS;
- original world frequency/speed units, defaults, randomization, and endpoint-repair behavior.
- whether the authoring note's shape weighting is implemented by each original MSTS runtime version in the same way.
