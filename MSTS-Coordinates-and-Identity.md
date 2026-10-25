# MSTS coordinates and identity

MSTS content uses a recurring spatial model: integer world-tile coordinates identify a region of the route, while local coordinates identify a position relative to that tile. Files serialize that model in several different tuple orders and often combine it with object IDs, graph indices, flags, or orientation. These records are related, but they are not interchangeable representations of one universal `Location` structure.

This page defines shared terminology for those records. File-specific pages remain authoritative for each record's complete grammar and behavior.

**On this page**

- **Spatial model:** [World tiles](#world-tiles) · [Local coordinates](#local-coordinates) · [Location record catalog](#location-record-catalog)
- **Identity and transforms:** [Identity domains](#identity-domains) · [Orientation](#orientation)
- **Use and preservation:** [Comparison and normalization](#comparison-and-normalization) · [Preservation rules](#preservation-rules) · [Open questions](#open-questions)

## Terminology

Use these terms consistently:

| Term | Meaning |
| --- | --- |
| **Tile coordinate** | Signed integer X and Z values identifying a world tile. |
| **Local coordinate** | X, Y, or Z position relative to a tile's origin. |
| **World location** | A tile coordinate plus local coordinates sufficient to identify a spatial point. This is a documentation concept, not one serialized MSTS record type. |
| **Placed-object position** | A local `Position ( x y z )` whose tile is supplied by the containing world filename. |
| **Normalized location** | A comparison form in which out-of-range local X/Z values have been carried into adjacent tile coordinates. It must not replace the serialized values during a lossless round trip. |
| **World-object identity** | At minimum `(world tile X, world tile Z, UiD)` for an object in a `.w` file. |
| **Graph identity** | An index in a particular TDB, RDB, path, section, shape, or item collection. Its owning collection is part of the identity. |
| **Serialized coordinates** | The raw numbers and ordering stored in a source record. |
| **Geographic coordinates** | Longitude and latitude on the earth, distinct from MSTS tile/local coordinates and projection intermediates. |
| **Runtime coordinates** | Coordinates converted to an implementation's internal origin, axes, handedness, or numeric types. |

Terms such as `WorldLocation` in implementation source code describe an implementation model. They should not be presented as names of MSTS grammar records unless that token is actually serialized.

## World tiles

Ordinary MSTS world tiles are 2,048 metres square. World filenames encode signed tile X and Z coordinates as:

```text
w<signed-six-digit-X><signed-six-digit-Z>.w
```

For example, `w-011283+014482.w` identifies tile X `-11283` and tile Z `14482`. Terrain files address the same route grid through a different encoded basename and must not be decoded as world filenames.

A world object's tile is normally implicit in the `.w` filename. Other records, including path points and TDB locations, serialize tile coordinates explicitly.

## Local coordinates

Local X and Z are horizontal offsets relative to the tile centre. Local Y is elevation where the record includes it. For an ordinary 2,048-metre tile, a normalized local X or Z normally lies in the half-open interval $[-1024, 1024)$, subject to producer boundary conventions and floating-point tolerance.

The same physical point can be serialized relative to adjacent tiles. A validator may normalize locations for comparison, but a preservation writer must retain the original tile and local values.

Do not assume every location has three local components. `RouteStart` omits Y, and `TrItemPData` is a two-dimensional local form. Do not synthesize a missing elevation merely because an implementation's runtime type contains one.

## Location record catalog

The recurring records use these serialized orders:

| Context or record | Serialized order | Tile source | Notes |
| --- | --- | --- | --- |
| World `Position` | `x y z` | Containing `.w` filename | Local placement only. Commonly paired with `QDirection` or `Matrix3x3`. |
| `.trk` `RouteStart` | `tile-x tile-z local-x local-z` | Record | Horizontal start location; no serialized elevation or orientation. |
| `.act` location-event `Location` | `tile-x tile-z local-x local-z radius` | Record | Horizontal trigger location plus radius; the fifth value is not elevation. See [activity trigger records](MSTS-Activity-Files#trigger-records). |
| `.act` loose-consist `Tile` | `tile-x tile-z local-x local-z` | Record | Horizontal track-placement anchor; orientation is a separate `Direction` value. See [activity objects](MSTS-Activity-Files#activity-objects-and-loose-consists). |
| `.act` speed-zone `StartPosition` / `EndPosition` | `tile-x tile-z local-x local-z` | Record | Two horizontal endpoints; no serialized elevation, radius, or per-zone speed. See [restricted-speed zones](MSTS-Activity-Files#restricted-speed-zones). |
| `.mkr` `Marker` | `longitude latitude label category` | Record | Longitude and latitude are decimal degrees; projected tile/local position is derived editor state. |
| `.pat` `TrackPDP` | `tile-x tile-z local-x local-y local-z flag-1 flag-2` | Record | Spatial path anchor plus two path/editor state values. It is not a world object. |
| World `JNodePosn` | `tile-x tile-z local-x local-y local-z` | Record | Junction-related position inside a placed track object; repeated records can occur. |
| TDB/RDB `TrItemRData` | `local-x local-y local-z tile-x tile-z` | Record | Redundant world location for a track item. Note that local values come first. |
| TDB/RDB `TrItemPData` | `local-x local-z tile-x tile-z` | Record | Optional two-dimensional location form accepted for several item types. |
| TDB node compound `UiD` | world tile, object UID, unresolved value, location tile/local coordinates, direction values | Record | Combines cross-file identity and a second spatial/orientation description; it is not the scalar world-object `UiD`. |
| `TrVectorSection` placement | section/shape and world-object identity fields, then location tile/local coordinates and direction | Record | Couples geometry indices, placed-object identity, position, and direction. See the TDB schema for exact ordering. |
| Terrain tile basename | encoded tile key and zoom | Filename | Refers to the same route grid through a separate filename encoding. |

Tuple shape alone is insufficient to identify a record. In particular, the five coordinate values of `TrackPDP`, `JNodePosn`, and `TrItemRData` do not appear in the same order or carry the same ownership semantics.

## Identity domains

MSTS uses several independent identity and index spaces:

| Identity | Scope and base |
| --- | --- |
| World object `UiD` | Scalar ID stored in a world object. `(tile X, tile Z, UiD)` is a common cross-file lookup tuple, but an observed route copy reuses that tuple across `TrackObj` and `Static`; retain the object type and diagnose collisions. |
| TDB/RDB track-node index | One-based within the containing database; element zero is reserved by examined implementations. |
| TDB/RDB track-item ID | Zero-based within the containing `TrItemTable`. |
| Path point index | Zero-based within one file's `TrackPDPs` collection. |
| Path-node index | Zero-based within one file's `TrPathNodes` collection; `0xFFFFFFFF` is used as a no-link sentinel in the examined lineage. |
| Track-section and track-shape IDs | External numeric contracts resolved through compatible global or route `tsection.dat` data. |
| File basename identity | Context-dependent names connecting route, database, path, service, consist, vehicle, and asset files. |

An integer is not a durable identifier without its domain. A value of `12` can independently mean a world UID, track item, path node, track section, or other selector. Models and diagnostics should therefore carry the owning file, collection, selector, and tile where applicable.

The scalar `UiD` inside a world object must not be merged with the compound TDB node `UiD (...)` record. The latter contains a world-object cross-reference plus additional unresolved, location, and direction values.

## Orientation

World objects commonly serialize either:

```text
QDirection ( x y z w )
```

or:

```text
Matrix3x3 ( nine-values )
```

TDB node and vector-section records also contain three direction values. Similar names or component counts do not prove that these are interchangeable orientation representations.

FTS/Open Rails and TSRE5 negate serialized Z components when converting several MSTS positions and quaternions to their internal graphics coordinates. This is implementation evidence for a handedness boundary, not permission to alter serialized signs. Also, quaternions $q$ and $-q$ describe the same rotation but are different byte/token representations.

## Comparison and normalization

A location comparison should proceed in layers:

1. Parse the record according to its own grammar and preserve the original numeric tokens.
2. Attach implicit context, such as the tile coordinate from a world filename.
3. Convert the tuple to a common semantic form without overwriting the source representation.
4. Normalize horizontal tile/local coordinates when comparing potentially equivalent positions.
5. Compare with a documented tolerance appropriate to the source precision and operation.
6. Check identity and ownership separately from geometric proximity.

Geometric coincidence does not establish identity. Two objects can occupy the same point with different UIDs, and a path point near a track section is not a track item or world object. Conversely, related TDB and world records can disagree spatially while still carrying matching identity references; report both facts.

## Preservation rules

- Preserve each record's original tuple order, numeric spelling, precision, and signs.
- Preserve explicit tile/local values even when they can be normalized to an adjacent tile.
- Keep absent dimensions absent; do not add Y or orientation fields to records that do not serialize them.
- Keep serialized and runtime coordinate systems separate.
- Preserve repeated locations such as `JNodePosn` in source order.
- Retain redundant locations such as `TrItemRData`, `TrItemPData`, and section distance independently, even when they disagree.
- Preserve scalar world UIDs, compound TDB `UiD` records, graph indices, and external section IDs as distinct types; retain the world-object token when a tile/UID pair is ambiguous.
- Diagnose out-of-range coordinates, dangling references, and conflicting redundant locations without destructive repair.

## Open questions

- Confirm original MSTS and editor boundary behavior at exactly `-1024` and `1024` local metres.
- Establish tolerances used by MSTS and Route Editor when matching path points, track items, and world objects to the track graph.
- Resolve every field in the compound TDB `UiD` record and the three-value direction tuples.
- Determine producer-specific normalization and rewrite behavior when a location lies outside its nominal tile.
- Confirm how `RouteStart` controls the initial camera or player position and how elevation is selected.
- Document terrain tile-key encoding and zoom levels in a shared derivation without conflating them with world filenames.

## Sources

- [[World files|MSTS-World-Files]]: tile filenames, local placement, object identity, orientation, and coordinate conversion.
- [[Track database|MSTS-Track-Database]]: compound node identity, vector-section placement, track-item location records, and index spaces.
- [[Path files|MSTS-Path-Files]]: `TrackPDP` locations and path-local indices.
- [[Route definition|MSTS-Route-Definition]]: four-value `RouteStart` structure.
- [[Marker files|MSTS-Marker-Files]]: longitude-first geographic guide markers and projection boundary.
- [[Terrain files|MSTS-Terrain-Files]]: encoded terrain tile names, sample dimensions, and the shared route grid.
- [[Kuju structured file format|MSTS-Kuju-Format]]: serialization and preservation boundaries common to these records.
