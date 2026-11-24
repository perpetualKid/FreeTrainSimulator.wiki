# Track database (`.tdb`)

An MSTS track database describes the connected rail network of a route and the operational items located on that network. Its two principal collections are **track nodes**, which form the graph and its geometry, and **track items**, such as signals, platforms, sidings, speedposts, and pickups.

The file normally resides in the route root. Its base name is supplied by the route's `.trk` definition and is conventionally the same as the route key. A road database (`.rdb`) is a separate file using the same `TrackDB` graph and table structure; road-backed level crossings and car spawners are covered where their cross-file ownership matters.

Stephen Dearne's community-researched [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf#page=2) states that the TDB syntax rules were not published in the MSTS documentation. The primer therefore supplies worked observations of Route Editor output, not an official schema. The descriptions below combine those observations with content samples and implementation evidence. Numeric fields follow the shared raw-value, unit, conversion, and uncertainty model in [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].

**On this page**

- **Foundations:** [Serialization](#serialization) · [Index spaces](#index-spaces)
- **Network model:** [Track graph](#track-graph) ([pins](#pins), [universal IDs](#universal-id-uid)) · [Vector nodes and sections](#vector-nodes-and-sections)
- **Track-item schemas:** [Overview](#track-items) · [Crossovers](#crossover-items) · [Signals](#signal-items) · [Speedposts](#speedpost-items) · [Level crossings](#level-crossing-items) · [Platforms and sidings](#platform-and-siding-items) · [Other point items](#pickup-hazard-sound-region-and-empty-items) · [Car spawners](#road-car-spawner-items)
- **Integration and reference:** [Coordinate model](#coordinate-model) · [Cross-file relationships](#cross-file-relationships) · [Validation](#validation-checklist) · [Implementation map](#fts-implementation-map) · [Open questions](#open-questions) · [Sources](#sources)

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

The shared terminology for typed reference domains, selector-qualified links, sentinels, ownership, reciprocal pairs, and resolution states is defined in [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]].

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
| [`SignalItem`](#signal-items) | Signal location and signal-specific links/directions. |
| [`SpeedPostItem`](#speedpost-items) | Speed limit, warning, resume, or milepost information. |
| [`PlatformItem`](#platform-and-siding-items) | One endpoint of a platform, linked to its opposite endpoint. |
| [`SidingItem`](#platform-and-siding-items) | One endpoint of a named siding, linked to its opposite endpoint. |
| [`CrossoverItem`](#crossover-items) | One track-side member of a reciprocal crossover pair. |
| [`LevelCrItem`](#level-crossing-items) | Rail- or road-side level-crossing location in the TDB or RDB that contains it. |
| [`PickupItem`](#pickup-hazard-sound-region-and-empty-items) | Fuel, water, freight, or other pickup location. |
| [`SoundRegionItem`](#pickup-hazard-sound-region-and-empty-items) | Boundary or point controlling track sound regions. |
| [`HazzardItem`](#pickup-hazard-sound-region-and-empty-items) | Hazard location; the token preserves the original spelling. |
| [`EmptyItem`](#pickup-hazard-sound-region-and-empty-items) | ID-only unused table slot, including slots left or reused by editors. |
| [`CarSpawnerItem`](#road-car-spawner-items) | One endpoint of a road-traffic interval in the RDB. |

Common child records include:

- `TrItemId ( id )`: zero-based item table ID;
- `TrItemRData ( x y z tileX tileZ )`: local position followed by tile coordinates;
- `TrItemSData ( distance extra )`: data related to location along the owning section; the exact interpretation of the second value varies or remains unclear;
- type-specific records containing names, flags, linked endpoint IDs, speed values, signal data, or crossover data.

Vector nodes connect to items through `TrItemRef` entries. A validator should verify that every reference is in range, that an item is associated with the expected node, and that paired records such as platform or siding endpoints link consistently.

### Crossover items

A `CrossoverItem` marks one of the two track positions joined by a fixed crossover shape. The logical crossover is represented by two TDB items: each member belongs to one vector node through that node's `TrItemRef` collection and identifies the other member in its type-specific data.

```text
CrossoverItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemRData ( x y z tile-x tile-z )
    CrossoverTrItemData ( linked-item-id shape-id )
)
```

Open Rails also accepts the common `TrItemPData` record in a crossover item, while the current FTS model does not retain it. Preserve that record when present rather than treating the parser difference as a format constraint.

| Record or field | Meaning and evidence |
| --- | --- |
| `TrItemId` | Zero-based ID of this member in `TrItemTable`. |
| `TrItemSData`, `TrItemRData` | Locate this member on its owning vector node using the common distance and world-location forms. |
| `linked-item-id` | Zero-based `TrItemTable` ID of the opposite crossover member. TSRE5 creates reciprocal pairs, validates the backlink, and offsets this value by the track-item offset when merging databases. These operations establish that it is an item ID, not a track-node index. The inherited FTS/Open Rails parser calls the property `TrackNode`; that name conflicts with the implemented reference behavior and should not be used as semantic evidence. |
| `shape-id` | Index of the crossover's `TrackShape` in the applicable `tsection.dat` shape table. TSRE5 passes the placed track shape index to both pair members. For shapes marked `CrossOverShape`, it transforms each `XoverPts` shape-local point into route coordinates, finds the two nearby vector-node positions, and creates one reciprocal pair for each point that resolves to exactly two tracks. |

The TDB Primer's worked junction and crossover examples on pages 21-25 show the two crossover members in `TrItemTable` and their ownership through vector-node `TrItemRef` records. This community observation corroborates the pair structure, but it is not an official field specification.

Crossovers differ from ordinary interactive world objects. They have no corresponding placed world-object record or world `TrItemId` owner in the evidence examined here. Their geometry dependency is instead the `TrackShape` selected by `shape-id`, including its paths and crossover points. TSRE5 diagnoses a world-file reference to a `CrossoverItem` as erroneous. This is independent implementation evidence; a route-preservation tool should report an observed world link without deleting either record automatically.

Crossover validation should check:

1. Each member is referenced by exactly one vector node and its common location records resolve to a point on that node.
2. `linked-item-id` is in range, is not the current item, selects another `CrossoverItem`, and that member links back to the current item.
3. Both members use the same `shape-id`; disagreement should be reported while retaining both raw values.
4. `shape-id` resolves to a `TrackShape`. When the definition supplies `CrossOverShape` and `XoverPts`, the two member locations should agree with one transformed crossover point within a documented tolerance. TSRE5's examined creation path transforms each declared point and asks its nearest-track lookup for candidates within `0.2` route-coordinate units; it creates a pair only when exactly two candidates are returned. This is a version-specific editor threshold and cardinality rule, not an MSTS tolerance or a universal validator cutoff.
5. No world object claims either member through `TrItemId`. Unexpected links, orphan members, non-reciprocal pairs, and unresolved shape IDs should remain recoverable rather than being deleted or renumbered during validation.

TSRE5's TDB validation reports missing crossover payloads and non-reciprocal links. Its optional auto-fix path can remove a reported item; that is a destructive editor policy, not a preservation rule. A read-only validator should report the broken pair and retain both records for repair decisions.

### Signal items

One `SignalItem` represents one signal head on the track network. A physical multi-head signal can therefore have several `SignalItem` records, all linked from `SignalUnit` records in one placed [[world `Signal` object|MSTS-World-Files]]. See [[signals and signal scripting|MSTS-Signals-and-Scripting]] for the route configuration, shape-subobject, aspect, and script layers.

Track-item and signal flag words, packed fields, selectors, and unknown bits follow [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]].

A representative TDB record is:

```text
SignalItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance flags )
    TrItemRData ( x y z tile-x tile-z )
    TrSignalType ( signal-flags direction rotation signal-subtype )
    TrSignalDirs ( direction-count
        TrSignalDir ( junction-node unknown-1 junction-path unknown-2 )
    )
)
```

Structured-text child order is not assumed to be significant. `TrSignalDirs` is optional and normally appears when the signal head is linked to a junction route.

| Record or field | Meaning and evidence |
| --- | --- |
| `TrItemId` | Zero-based index of this record in `TrItemTable`. |
| `TrItemSData` first value | Distance in metres along the owning vector node. FTS and TSRE5 use it as the track position. |
| `TrItemSData` second value | Hexadecimal item flags shared with other track-item types; exact bit meanings remain outside this slice. |
| `TrItemRData` | Redundant world location: local X, Y, Z followed by tile X and Z. It should resolve to the same track point as `TrItemSData`. |
| `TrSignalType` first value | Hexadecimal signal flags. Bit 0 is set for a junction-linked signal head in both FTS comments and TSRE5 authoring logic. TSRE5 also maps higher bits to enabled number plate, gradient plate, and `USER1` through `USER4` subobjects; a complete original MSTS bit table is not yet established. |
| `TrSignalType` second value | Facing direction along the owning vector node, observed and implemented as 0 or 1. |
| `TrSignalType` third value | Signal rotation angle. TSRE5 stores and applies it in radians; original-content confirmation of normalization and range remains needed. |
| `TrSignalType` fourth value | Signal subtype name, matched against the corresponding signal-head subtype from `sigcfg.dat`. |
| `TrSignalDirs` count | Number of following direction records. Readers should diagnose, but preserve, count mismatches. |

Each TDB `TrSignalDir` contains four integers. Current derived and independent implementations agree on these two fields:

- the first value is a one-based junction track-node index;
- the third value selects a diverging junction path, observed as 0 or 1.

The second and fourth values are preserved by TSRE5 but discarded by the FTS legacy parser. TSRE5 currently writes 1 and 0 respectively when creating a junction link. Those values are observations, not established constants, so a preservation reader must retain all four integers.

Do not substitute `TrSignalRDir` for `TrSignalDir`. The route `.tdb` stores node-based `TrSignalDir` records. The companion `.tit` item table can store six-value `TrSignalRDir` records for the same counted direction collection; TSRE5 explicitly switches between the two forms when writing `.tdb` and `.tit`.

Signal-item validation should check:

1. The item is referenced by exactly one owning vector node unless observed content establishes a valid exception.
2. `TrItemSData` and `TrItemRData` resolve to the same point on that vector node within a documented tolerance.
3. Direction is 0 or 1 and agrees with the head's facing orientation.
4. The signal subtype exists in `sigcfg.dat` and matches the linked world signal subobject.
5. Every `TrSignalDir` junction-node index resolves to a `TrJunctionNode`, and its selected path exists.
6. Every linked world `SignalUnit` selects database 0 for the rail TDB and points back to this `SignalItem` ID.

Missing world links, wrong track-item types, absent vector-node references, and mismatched signal subtypes are all diagnosed by TSRE5. The TDB Primer's pages 36-45 describe Route Editor signal-repair and TDB-rebuild behavior, but do not define every field above; implementation-derived meanings remain labeled accordingly.

### Speedpost items

`SpeedPostItem` covers four related trackside functions: mileposts, advance warnings, speed-limit signs, and resume signs. A placed [[world `Speedpost` object|MSTS-World-Files]] can reference one or more of these TDB items when the same sign applies to several tracks; route [[`speedpost.dat`|MSTS-Speedpost-Configuration]] supplies the separate authoring catalog.

The type-specific record is variable-length:

```text
SpeedPostItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemRData ( x y z tile-x tile-z )
    SpeedpostTrItemData ( flags [primary-value] [display-number] angle )
)
```

The brackets describe conditional fields, not literal syntax. FTS/Open Rails and TSRE5 support this base sequence:

1. `flags` is always first.
2. `primary-value` is present for mileposts, warnings, and speed-limit signs, but normally absent for resume signs. It is a displayed distance for a milepost and a speed value for warning and limit signs.
3. `display-number` is present when flag bit 4 is set.
4. `angle` is always the last value.

Do not parse or rewrite this block as a fixed four-value tuple. TSRE5 retains the actual value count, and its normal newly-created records contain three values for mileposts, warnings, and limits, but two for resume signs. Enabling the optional number adds one value. A preservation reader should retain the original flags, arity, and value sequence, including combinations it does not understand.

The low two flag bits select the subtype. This interpretation is shared by the derived FTS/Open Rails lineage and independent TSRE5 code:

| Bits 1-0 | Subtype | Normal base fields after `flags` |
| --- | --- | --- |
| `00` | Milepost | displayed distance, angle |
| `01` | Advance warning | speed, angle |
| `10` | Speed-limit sign | speed, angle |
| `11` | Resume sign | angle |

Additional flag meanings supported by both implementations, except where noted, are:

| Bit | Mask | Implementation-supported meaning |
| ---: | ---: | --- |
| 3 | `0x008` | TSRE5 uses this to add a speed value before the displayed number, notably for a milepost. Its original MSTS scope and wording are not established. |
| 4 | `0x010` | Include and display the optional `display-number` instead of the normal speed representation. |
| 5 | `0x020` | Applies to passenger trains. |
| 6 | `0x040` | Applies to freight trains. |
| 7 | `0x080` | Applies to both passenger and freight trains. |
| 8 | `0x100` | Speed is in miles per hour when set; implementations treat clear as metric kilometres per hour. |
| 9 | `0x200` | Display a decimal point in the optional number representation. |

Bits 5, 6, and 7 are not necessarily a conventional mutually exclusive enum in serialized content. Preserve their exact combination. Bit 2 and all unlisted bits remain unresolved.

FTS calls the `primary-value` property `Distance` because the same slot serves speedposts and mileposts. It also truncates a milepost value while parsing one bit-9 combination. That is implementation behavior, not an established serialization rule; preservation code should retain the numeric token without applying the truncation.

FTS and TSRE5 treat the final angle as radians. TSRE5 flips a speedpost by adding $\pi$ and normalizes newly authored angles around a full turn. The serialized format does not itself declare a required range, so readers should preserve out-of-range values while diagnostics may compare normalized angles.

Speedpost-item validation should check:

1. The item is referenced by an owning vector node and its two location forms resolve to the same track point.
2. The field count is compatible with the subtype and understood optional flags, while unknown combinations remain recoverable.
3. Every world link selects database 0 and resolves to this `SpeedPostItem`.
4. All TDB items linked from one world speedpost have the same low-two-bit subtype. TSRE5 diagnoses subtype disagreement.
5. Speed, displayed number, unit, train-class flags, and angle are compared across a multi-track group. TSRE5 propagates these values while editing, but only subtype equality is currently confirmed as an explicit load-time validation, so disagreement in the other fields should be reported without destructive normalization.

### Level-crossing items

`LevelCrItem` is a point on either the rail TDB or the road RDB. The item record itself has no crossing-specific payload in FTS/Open Rails or TSRE5; its meaning comes from its type, owning database, track location, and one or more [[world `LevelCr` links|MSTS-World-Files]].

```text
LevelCrItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemPData ( x z tile-x tile-z )
    TrItemRData ( x y z tile-x tile-z )
)
```

`TrItemPData` occurs in the Open Rails parser and TSRE5 authoring path but is not required by the current FTS `LevelCrossingItem` model. Its two-dimensional local/tile position is redundant with the other location forms. A preservation parser should retain it when present rather than treating the FTS coverage difference as evidence that it is invalid.

The same grammar is used in both databases. Database ownership is therefore external to the item block:

| Owning file | World selector | Role |
| --- | ---: | --- |
| Rail `.tdb` | 0 | Location of the crossing on a rail vector node. |
| Road `.rdb` | 1 | Location of the crossing on a road vector node. |

TSRE5 creates one TDB item and one RDB item for each rail-road intersection detected while authoring a crossing. It then writes the rail links followed by the road links in the world object. This establishes a useful pairing convention for that editor, but it does not prove that MSTS requires alternating or grouped order, exactly one pair, or equal rail and road counts in every serialized record. Readers should retain each link's selector and order.

Locally preserved Route Editor guidance independently describes road/track overlap placement, a track-item marker for each track lane, stopping road traffic on the placed lane, and a second crossing on the opposite side for opposing traffic. It also describes an invisible crossing that still halts traffic. The notes do not define the TDB/RDB serialized pairing or say how "lane" maps to TSRE5's intersection count; preserve both accounts without treating them as identical. Source identities and provenance limits are recorded in [[the research register|MSTS-Research-Sources#level-crossing-authoring-evidence]].

Level-crossing item validation should check:

1. The item belongs to exactly one vector node in its owning database unless observed content establishes a valid exception.
2. `TrItemSData`, `TrItemPData` when present, and `TrItemRData` resolve to the same point within a documented tolerance.
3. Every world link uses the selector for the item's actual database and resolves to a `LevelCrItem` at that zero-based item ID.
4. The corresponding rail and road locations describe a geometric intersection near the placed world object. Pairing inferred from link order or `LevelCrData` should be diagnosed separately from raw link validity.
5. Missing, duplicate, or orphan links are reported without deleting the item or renumbering either database.

### Platform and siding items

Platforms and sidings are extents rather than point objects. MSTS represents each extent with two TDB track items, one at each endpoint, plus one placed [[world `Platform` or `Siding` object|MSTS-World-Files]] that references both item IDs.

The endpoint records share this structure:

```text
PlatformItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemRData ( x y z tile-x tile-z )
    PlatformTrItemData ( endpoint-flags linked-item-id )
    PlatformName ( platform-name )
    Station ( station-name )
    PlatformMinWaitingTime ( seconds )
    PlatformNumPassengersWaiting ( count )
)

SidingItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemRData ( x y z tile-x tile-z )
    SidingTrItemData ( endpoint-flags linked-item-id )
    SidingName ( siding-name )
)
```

Structured-text child order is not assumed to be significant. Both FTS and TSRE5 parse the two type-specific data records as a hexadecimal flags value followed by a zero-based `TrItemTable` index. For a valid pair, endpoint A's `linked-item-id` identifies endpoint B and endpoint B links back to A. The linked record must have the same item type and must not be the record itself.

| Record or field | Meaning and evidence |
| --- | --- |
| `TrItemSData`, `TrItemRData` | Locate this endpoint on its owning vector node, using the same redundant distance and world-location forms as other track items. |
| `endpoint-flags` | Type-specific hexadecimal flags. TSRE5 interprets bit 0 as disabled for both platforms and sidings. Other bits are not established here and must be retained. |
| `linked-item-id` | Reciprocal ID of the other endpoint. FTS and TSRE5 agree on this field, and TSRE5 checks it against the two IDs carried by the world object. |
| `PlatformName` | Platform display/operational name. |
| `Station` | Station name to which the platform belongs. |
| `PlatformMinWaitingTime` | Integer minimum waiting time. FTS names the field as a time and TSRE5 exposes it as such; the serialized record does not declare a unit, so seconds is the implementation interpretation pending primary confirmation. |
| `PlatformNumPassengersWaiting` | Integer initial or configured passenger count. Exact MSTS lifecycle behavior remains to be tested. |
| `SidingName` | Display/operational name of the siding. |

TSRE5 writes the platform name, station name, minimum waiting time, and passenger count to both platform endpoints when editing them. It similarly writes the siding name to each endpoint. A validator should compare the duplicated values and report disagreement, but preservation tooling should retain both serialized copies rather than silently choosing one.

TSRE5 creates a new pair on one vector node with endpoints initially two metres apart and writes `0xFFFF0000` to the second endpoint's type-specific flags. That is TSRE5 authoring behavior, not evidence that MSTS requires that value or limits paired endpoints to that initial separation. The full flag layout and Route Editor's endpoint-order convention remain open questions.

Platform and siding validation should check:

1. Each endpoint is referenced by exactly one owning vector node and resolves consistently through `TrItemSData` and `TrItemRData`.
2. Both linked IDs exist, identify the same item type, are distinct, and form an A-to-B/B-to-A pair.
3. Exactly one compatible world object references both endpoints, unless observed content establishes a valid exception.
4. Both world references select database 0 and their item IDs agree with the reciprocal TDB pair.
5. Names and, for platforms, station/waiting/passenger values agree across the pair; disagreements are diagnosed without data loss.
6. The two endpoints define a valid track span. Do not compute length as a simple difference of section distances unless both belong to the same vector node.

### Pickup, hazard, sound-region, and empty items

These four compact item forms share the same table and vector-node ownership model, but their type-specific payloads and world relationships differ.

#### Pickup items

```text
PickupItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemPData ( x z tile-x tile-z )
    TrItemRData ( x y z tile-x tile-z )
    PickupTrItemData ( current-quantity flags )
)
```

Open Rails and TSRE5 accept the common `TrItemPData` record and parse `PickupTrItemData` as one numeric value followed by hexadecimal flags. TSRE5 treats the first value as the pickup's current content: editing it changes whether the pickup is empty or broken, while the world object's `PickupCapacity` remains the configured capacity and feed rate. The second value's bit layout remains unresolved. The current FTS `PickupItem` model retains only `TrItemId`, `TrItemSData`, and `TrItemRData`; this coverage difference must not be used to discard the other records.

A pickup item normally belongs to one rail vector node and is selected by a [[world `Pickup` object|MSTS-World-Files]] through `TrItemId ( 0 item-id )`. Preserve multiple or nonzero-selector links if encountered, but diagnose them separately from the ordinary one-item rail relationship.

#### Hazard items

```text
HazzardItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemPData ( x z tile-x tile-z )
    TrItemRData ( x y z tile-x tile-z )
)
```

The serialized TDB token is `HazzardItem`, preserving the historical spelling, while the world token is `Hazard`. No hazard-specific TDB payload is parsed by FTS/Open Rails or TSRE5. Open Rails and TSRE5 accept `TrItemPData`; the current FTS model omits it. A world hazard normally selects one rail `HazzardItem` through `TrItemId ( 0 item-id )`.

#### Sound-region items

```text
SoundRegionItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemPData ( x z tile-x tile-z )
    TrItemRData ( x y z tile-x tile-z )
    TrItemSRData ( value-1 track-type rotation )
)
```

FTS/Open Rails parse `TrItemSRData` as two integers followed by one float. Independent TSRE5 stores all three as numeric values and supplies the strongest current semantic evidence. The numeric track type selects the separate [[`ttype.dat` catalog|MSTS-Track-Types]]:

- `value-1` is initialized to zero and remains unresolved;
- `track-type` is compared with and edited from the world object's `SoundregionTrackType`;
- `rotation` is used as the sound-region direction, flipped by adding $\pi$, and mirrored by the world object's `SoundregionRoty`.

TSRE5 can link one world sound region to several TDB `SoundRegionItem` records on nearby tracks. It creates one item per selected vector node and retains a separate rotation in every item. This supports repeatable world links but does not establish a fixed MSTS cardinality or search tolerance. Preserve every item payload independently, including disagreement among linked rotations or track types.

#### Empty items

```text
EmptyItem (
    TrItemId ( item-id )
)
```

`EmptyItem` is an ID-only table entry in both the rail TDB and road RDB. It has no location or type-specific payload and should not appear in a vector node's `TrItemRef` collection or a world object's `TrItemId` records. TSRE5 converts deleted items to `EmptyItem`, removes their vector-node references, and can reuse such IDs when its empty-slot option is enabled. That is editor behavior, but it demonstrates that an empty entry is not by itself proof of database corruption. Preserve its table position unless a coordinated compaction rewrites every affected reference.

Validation for this group should check:

1. Every nonempty item is owned by exactly one compatible vector node and all present location forms resolve consistently.
2. Pickup and hazard world links select database 0 and resolve to the corresponding TDB type; sound-region links are repeatable but each must select a `SoundRegionItem`.
3. `PickupTrItemData`, `TrItemSRData`, and common `TrItemPData` are retained even when the active runtime model does not use them.
4. A sound region's world track type agrees with each linked item's second `TrItemSRData` value; disagreement is reported without normalization.
5. Empty items have no graph or world references. Removing or reusing an empty slot must not renumber unrelated track items implicitly.

### Road car-spawner items

`CarSpawnerItem` occurs in the road database rather than the rail TDB. A normal road-traffic interval is represented by two RDB items, each owned by a road vector node through `TrItemRef`, and one [[world `CarSpawner` object|MSTS-World-Files]] that references both item IDs. Route [[`carspawn.dat`|MSTS-Car-Spawner-Configuration]] supplies the separate traffic-shape catalog.

```text
CarSpawnerItem (
    TrItemId ( item-id )
    TrItemSData ( section-distance common-value )
    TrItemRData ( x y z tile-x tile-z )
)
```

FTS and TSRE5 both read this as a common-location-only item. TSRE5 also writes only these common records. `CarSpawnerTrItemData` exists in implementation token tables, but no parser, writer, or observed semantic use was found in the examined code. Token presence alone does not establish that such a child record belongs in the MSTS RDB grammar.

The two endpoints do not contain serialized reciprocal IDs. Their pairing and order come from the two repeated world links. TSRE5 happens to reuse its platform/siding pair-creation routine and keeps reciprocal IDs in a shared in-memory array, but its `CarSpawnerItem` writer does not serialize that array. Do not synthesize a type-specific block from this implementation detail.

The first world link is the start endpoint and the second is the destination in the examined runtimes. FTS first attempts to follow the connected road graph from the first location to the second; if that fails, it reverses direction and tries again. The endpoints can therefore span several connected road vector nodes and need not belong to the same node. Link order controls traffic direction even when the stored world transform faces another way.

Car-spawner validation should check:

1. Each endpoint ID exists in the RDB, identifies a `CarSpawnerItem`, and is referenced by exactly one road vector node.
2. `TrItemSData` and `TrItemRData` resolve to the same point on that node within a documented tolerance.
3. One compatible world `CarSpawner` references two distinct endpoint IDs using selector 1, retaining their source order.
4. A connected road route exists from the first endpoint to the second in either traversal orientation. Report disconnected endpoints without reordering the links.
5. Additional, missing, repeated, or non-1 selectors are preserved and diagnosed. Do not infer pairing from table adjacency or add `CarSpawnerTrItemData` merely because a token name exists.

## Coordinate model

MSTS divides the world into integer-addressed tiles. Positions combine:

- tile X and Z, locating a large world tile;
- local X, Y, and Z, locating a point relative to that tile;
- orientation values where required.

The same physical entity may have related coordinates in the `.tdb` and a world file. Do not assume duplicate coordinate fields are interchangeable: some identify the world object, while others place the network node or track item.

The common terminology and contrasting tuple orders for `TrItemRData`, `TrItemPData`, `TrackPDP`, `JNodePosn`, `RouteStart`, and world `Position` are cataloged in [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]].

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
- Crossover items form reciprocal same-shape pairs, each owned by one vector node and not by a world object.
- World speedposts resolve to subtype-compatible `SpeedPostItem` records, preserving their variable-length data.
- World level crossings resolve selector-0 links through the TDB and selector-1 links through the RDB; every selected item is a `LevelCrItem`.
- Paired platform and siding items refer to one another.
- Pickup, hazard, and sound-region world links resolve to the matching item type; empty items have no graph or world owners.
- World car spawners retain two ordered selector-1 links to RDB `CarSpawnerItem` endpoints connected by the road graph.
- Section and shape indices exist in the combined global and route track-section definitions.
- World tiles and UIDs resolve to compatible placed objects where such objects are expected.
- Tile/local coordinate pairs are normalized consistently at tile boundaries.
- Unknown flags and fields are retained during round trips.

## FTS implementation map

This page describes the format and domain relationships. FTS-specific import behavior below is implementation evidence, not an original MSTS requirement.

| Concern | FTS source |
| --- | --- |
| Select `TrackDB` root | [`TrackDatabaseFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackDatabaseFile.cs) |
| Parse graph, nodes, pins, `UiD`, vector sections | [`Track.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Track.cs) |
| Parse item variants | [`TrackItem.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/TrackItem.cs) |
| Parse road items | [`RoadTrack.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/RoadTrack.cs) |
| Resolve track sections and shapes | [`TrackSectionsFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackSectionsFile.cs) |
| Convert to the FTS domain model | [`TrackModelImportHandler.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Models.Imported/ImportHandler/TrainSimulator/TrackModelImportHandler.cs) |

The FTS source retains ancestry from Open Rails but is actively separating legacy parsing from its immutable internal domain model. Comparing both implementations is useful for history; observed behavior in original MSTS content remains the final evidence for undocumented fields.

### FTS import normalization

`TrackModelImportHandler` converts the parsed TDB into the FTS track model and applies these repairs. They are FTS implementation contracts, not original MSTS rules; trace diagnostics are emitted for the cases noted:

- **Vector-section end points** are computed from each section's own start location, heading, and `tsection.dat` geometry, keeping the start elevation. The next section's stored start, or for the last section the linked node, is not used as the end point because it can be inconsistent with the geometry.
- **Track items without a valid location** but referenced by a vector node are relocated by walking that node's sections for the item's first `TrItemSData` distance. Items with no location and no owning node become `EmptyTrackItem` placeholders so that item indices stay stable.
- **Platform and siding pairs** are accepted when their link fields are reciprocal. If the names of such a pair differ, the longer trimmed name is applied to both. Unpaired items are then matched by identical name and relinked. An item with no match is replaced by an `EmptyTrackItem`. Each of these repairs emits a warning.
- **Missing section or shape indices** produce warnings; a junction whose shape is missing has no derived switch characteristics.
- **Non-consecutive node indices** are reported as errors.

These repairs make imperfect content usable but lose information. Diagnostics must remain visible, and a writer must not treat the repaired model as a faithful image of the source file.

## Open questions

- Confirm the semantic meaning and bit layout of both vector-section flags across a representative route corpus.
- Name and define the integer discarded in `UiD` and the commonly `00` vector-section field.
- Complete the pickup, sound-region, speedpost, signal, level-crossing, platform/siding, and car-spawner unknown fields and flag tables from original evidence.
- Test malformed and producer-specific crossover pairs, shape disagreements, and crossover-point tolerances against original content and the MSTS Route Editor.
- Establish exact consistency rules between `.tdb` vector sections and world-file track objects.
- Record repair behavior of the MSTS Route Editor for stale counts, orphan items, and broken links.
- Determine which TSRE versions rewrite unchanged TDB/RDB, `.tit`/`.rit`, and route `tsection.dat` files on save, and whether the rewritten output stays loadable. A single [Elvas Tower report](https://www.elvastower.com/forums/index.php?/topic/39544-tdb-corrupted-after-saving-the-route/) (15 March 2026, TSRE version not stated) describes an open-and-save without edits that regenerated `tsection.dat`, `.rit`, `.tit`, `.rdb`, and `.tdb` as larger files (the new `.tdb` had 39 extra lines and, per the reporter, an identical `TrItemId` number), after which TSRE crashed on reload until the original `.tdb` was restored. This is one practitioner observation with unknown cause; it supports keeping editor output and its source TDB distinct in FTS diagnostics, not any conclusion about the format.

## Sources

- Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf), especially pages 2, 4-8, 21-31, and 36-45: worked TDB/world examples, track items, `tsection.dat` relationships, and Route Editor repair/rebuild behavior. See the [[source register|MSTS-Research-Sources]] for file identity and limitations.
- FTS source files linked in the implementation map above.
- Open Rails [`TrackDatabaseFile.cs`](https://github.com/openrails/openrails/blob/master/Source/Orts.Formats.Msts/TrackDatabaseFile.cs), an earlier implementation with useful field comments and history.
- TSRE5 [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TRitem.cpp), [`TDB.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TDB.cpp), and [`TSectionDAT.cpp`](https://github.com/GokuMK/TSRE5/blob/af99c14a9f42b6e0f02b7e1a4fd5c1e9f46dbecf/TSectionDAT.cpp): independent track-item parsing and authoring, including crossover pairing and common-only RDB car-spawner endpoints. See the [[source register|MSTS-Research-Sources]] for the TSRE5vc successor and version scoping.
- Elvas Tower, [TDB corrupted after saving the route](https://www.elvastower.com/forums/index.php?/topic/39544-tdb-corrupted-after-saving-the-route/), 15 March 2026: practitioner report of an editor rewrite failure; see the open questions above.
- Open Rails [Use of MSTS Files](https://open-rails.readthedocs.io/en/latest/compatibility.html#msts-files-used-in-whole-or-part-by-open-rails), confirming `.tdb` compatibility and its route context.

See [[MSTS content|MSTS-Content]] for the documentation roadmap.