# Track database (`.tdb`)

An MSTS track database describes the connected rail network of a route and the operational items located on that network. Its two principal collections are **track nodes**, which form the graph and its geometry, and **track items**, such as signals, platforms, sidings, speedposts, and pickups.

The file normally resides in the route root. Its base name is supplied by the route's `.trk` definition and is conventionally the same as the route key. A road database (`.rdb`) uses closely related structures but is a separate file and is not covered in detail here.

Stephen Dearne's community-researched [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf#page=2) states that the TDB syntax rules were not published in the MSTS documentation. The primer therefore supplies worked observations of Route Editor output, not an official schema. The descriptions below combine those observations with content samples and implementation evidence.

## Serialization

FTS reads `.tdb` through the [[Kuju structured file format|MSTS-Kuju-Format]] text reader. A representative outline is:

```text
SIMISA...signature...

TrackDB (
    TrackNodes ( node-count
        TrackNode ( ... )
    )
    TrItemTable ( item-count
        SignalItem ( ... )
        PlatformItem ( ... )
    )
)
```

This is an outline, not a complete valid route database. Record contents and order are expanded below.

## Index spaces

Several index spaces coexist and must not be confused:

| Index | Base | Refers to |
| --- | ---: | --- |
| Track-node index | 1 | Entry in `TrackNodes`; implementations reserve element 0 as null. |
| Track-item ID | 0 | Entry in `TrItemTable`; `TrItemId` is expected to equal its table position. |
| Section index | Defined externally | Track geometry in global or route `tsection.dat`. |
| Shape index | Defined externally | Track shape/path definition in `tsection.dat`. |
| World object UID | Per world tile | Placed object in the referenced world (`.w`) file. |

The declared node count therefore produces an in-memory collection of count plus one, while the declared track-item count produces a zero-based collection of that size.

## Track graph

Each `TrackNode` has a subtype and a set of `TrPin` connections to other nodes.

| Node subtype | Role |
| --- | --- |
| `TrVectorNode` | A directed run of one or more track vector sections between junction or end nodes. It may reference track items located along the run. |
| `TrJunctionNode` | A switch or junction associated with a track shape and a selected route. |
| `TrEndNode` | A physical or unfinished end beyond which a train cannot continue. |

FTS also recognizes tokens for signal, level-crossing, and track-crossing node forms in the shared token vocabulary; the ordinary rail graph model centers on vector, junction, and end nodes.

### Pins

`TrPins` starts with the number of inbound and outbound pins and then contains that many `TrPin` records. Each pin stores:

- `Link`: the one-based index of the connected track node;
- `Direction`: which end of a vector node the connection reaches.

A valid link is greater than zero and no greater than the declared track-node count. Graph validation should also check reciprocal connectivity and the expected number of pins for each node type.

### Universal ID (`UiD`)

Junction and end nodes carry a `UiD` record. FTS parses, in order:

1. world-file tile X and Z;
2. world object ID;
3. one integer currently discarded by the legacy parser;
4. location tile X and Z;
5. local X, Y, and Z coordinates;
6. three direction angles/components.

The world-file tile and object ID cross-reference the visible object in a `.w` file. The separately stored location tile should normally agree with the world tile, but readers encounter inconsistencies and should diagnose them explicitly.

## Vector nodes and sections

A `TrVectorNode` contains:

- `TrVectorSections`: an ordered array of physical section placements;
- `TrItemRefs`: zero-based indices into `TrItemTable` for items belonging to this vector node;
- two pins, connecting its two ends into the graph.

For each vector section, FTS currently reads the following positional fields:

| Field | Meaning |
| --- | --- |
| Section index | Geometry index in `tsection.dat`. |
| Shape index | Shape/path index in `tsection.dat`. |
| World tile X, Z | Tile containing the corresponding world object. |
| World-file UID | Object ID in that tile's `.w` file. |
| Flag 1 | Not completely understood; usually 0, sometimes 2, and may relate to junction pin selection. |
| Flag 2 | Not completely understood; usually 1, often 0 for reversed curved track, and sometimes 2. |
| Reserved text/value | Commonly observed as `00`; the legacy parser consumes but does not interpret it. |
| Location | Tile X, tile Z, then local X, Y, Z. |
| Direction | Three orientation values. |

The sequence gives the start position and orientation of each section. Its length and curvature come from the referenced `tsection.dat` section. Consequently, the `.tdb` cannot be interpreted geometrically in isolation.

The primer's minimal track example on [pages 5-8](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf#page=5) compares a `TrVectorSection` with its world-file `TrackObj`. It supports the section/shape index and world-object relationships and demonstrates the failure risk when TDB and world records diverge. It does not fully define the two flags or reserved value, so those remain explicitly uncertain.

## Track items

`TrItemTable` is a heterogeneous list. FTS currently recognizes these item tokens in the rail database:

| Token | Purpose |
| --- | --- |
| `SignalItem` | Signal location and signal-specific links/directions. |
| `SpeedPostItem` | Speed limit, warning, resume, or milepost information. |
| `PlatformItem` | One endpoint of a platform, linked to its opposite endpoint. |
| `SidingItem` | One endpoint of a named siding, linked to its opposite endpoint. |
| `CrossoverItem` | One side of a crossover and its node/shape association. |
| `LevelCrItem` | Rail-side level-crossing location. |
| `PickupItem` | Fuel, water, freight, or other pickup location. |
| `SoundRegionItem` | Boundary or point controlling track sound regions. |
| `HazzardItem` | Hazard location; the token preserves the original spelling. |
| `EmptyItem` | Placeholder, often evidence of incomplete or damaged content. |

Common child records include:

- `TrItemId ( id )`: zero-based item table ID;
- `TrItemRData ( x y z tileX tileZ )`: local position followed by tile coordinates;
- `TrItemSData ( distance extra )`: data related to location along the owning section; the exact interpretation of the second value varies or remains unclear;
- type-specific records containing names, flags, linked endpoint IDs, speed values, signal data, or crossover data.

Vector nodes connect to items through `TrItemRef` entries. A validator should verify that every reference is in range, that an item is associated with the expected node, and that paired records such as platform or siding endpoints link consistently.

## Coordinate model

MSTS divides the world into integer-addressed tiles. Positions combine:

- tile X and Z, locating a large world tile;
- local X, Y, and Z, locating a point relative to that tile;
- orientation values where required.

The same physical entity may have related coordinates in the `.tdb` and a world file. Do not assume duplicate coordinate fields are interchangeable: some identify the world object, while others place the network node or track item.

## Cross-file relationships

```mermaid
flowchart LR
    TRK[Route .trk] -->|base filename| TDB[Track database .tdb]
    TDB -->|section and shape indices| TSECTION[Global and route tsection.dat]
    TDB -->|tile and world UID| WORLD[World .w files]
    PATH[Path .pat] -->|tile positions resolved on graph| TDB
    ACT[Activities and services] --> PATH
```

Global `tsection.dat` supplies the shared section and shape tables. A route-local `tsection.dat` can add route-specific dynamic track paths. World files place the visible track objects corresponding to database records. Paths are a separate graph-like structure whose points must be resolved onto this network.

## Validation checklist

- The root contains `TrackDB`, `TrackNodes`, and `TrItemTable` blocks.
- Declared counts agree with the records actually present.
- Node 0 is unused; all pin links refer to nodes in the range 1 through the declared count.
- Track-item IDs match their zero-based table positions.
- Every `TrItemRef` points to an existing item.
- Paired platform and siding items refer to one another.
- Section and shape indices exist in the combined global and route track-section definitions.
- World tiles and UIDs resolve to compatible placed objects where such objects are expected.
- Tile/local coordinate pairs are normalized consistently at tile boundaries.
- Unknown flags and fields are retained during round trips.

## FTS implementation map

| Concern | FTS source |
| --- | --- |
| Select `TrackDB` root | [`TrackDatabaseFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackDatabaseFile.cs) |
| Parse graph, nodes, pins, `UiD`, vector sections | [`Track.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Track.cs) |
| Parse item variants | [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs) |
| Resolve track sections and shapes | [`TrackSectionsFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackSectionsFile.cs) |
| Convert to the FTS domain model | [`TrackModelImportHandler.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Models.Imported/ImportHandler/TrainSimulator/TrackModelImportHandler.cs) |

The FTS source retains ancestry from Open Rails but is actively separating legacy parsing from its immutable internal domain model. Comparing both implementations is useful for history; observed behavior in original MSTS content remains the final evidence for undocumented fields.

## Open questions

- Confirm the semantic meaning and bit layout of both vector-section flags across a representative route corpus.
- Name and define the integer discarded in `UiD` and the commonly `00` vector-section field.
- Document every type-specific track-item record and its flags.
- Establish exact consistency rules between `.tdb` vector sections and world-file track objects.
- Record repair behavior of the MSTS Route Editor for stale counts, orphan items, and broken links.

## Sources

- Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf), especially pages 2, 4-8, 21-31, and 36-45: worked TDB/world examples, track items, `tsection.dat` relationships, and Route Editor repair/rebuild behavior. See the [[source register|MSTS-Research-Sources]] for file identity and limitations.
- FTS source files linked in the implementation map above.
- Open Rails [`TrackDatabaseFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/TrackDatabaseFile.cs), an earlier implementation with useful field comments and history.
- Open Rails [Use of MSTS Files](https://open-rails.readthedocs.io/en/latest/compatibility.html#msts-files-used-in-whole-or-part-by-open-rails), confirming `.tdb` compatibility and its route context.

See [[MSTS content|MSTS-Content]] for the documentation roadmap.