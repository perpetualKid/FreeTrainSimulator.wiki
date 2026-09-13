# MSTS references, collections, and graphs

MSTS files contain many integers and strings that only acquire meaning from their context. A value can be an array position, a collection-local ID, a selector-qualified database reference, an external section index, or a filename resolved through content-specific search rules. Treating all of these as generic IDs causes broken links, accidental renumbering, and lossy rewrites.

This page defines shared terminology and preservation rules for references, counted collections, ownership, and graph relationships. File-specific pages remain authoritative for each record's exact grammar.

**On this page**

- **References:** [Reference model](#reference-model) · [Reference families](#reference-families) · [Index bases and sentinels](#index-bases-and-sentinels)
- **Collections and graphs:** [Counted collections](#counted-collections) · [Order and duplicates](#order-and-duplicates) · [Ownership and reciprocity](#ownership-and-reciprocity)
- **Resolution:** [Resolution states](#resolution-states) · [Validation](#validation) · [Preservation rules](#preservation-rules)

## Terminology

| Term | Meaning |
| --- | --- |
| **Reference** | A serialized value or tuple intended to identify another record, collection member, file, or resource. |
| **Reference domain** | The collection, file, database, namespace, or lookup context in which an identifier has meaning. |
| **Selector** | A value that chooses the reference domain before another value identifies an entry in that domain. |
| **Index** | A numeric position or key interpreted within one collection. Its base and valid range belong to that collection's schema. |
| **Sentinel** | A reserved value representing no target, termination, or another state instead of an ordinary index. |
| **Declared count** | A serialized number associated with a collection. It can describe record count, capacity, upper bound, or another producer-specific quantity. |
| **Actual cardinality** | The number of child records that can be enumerated from the serialized block. |
| **Owner** | The record or collection that gives another record its structural membership or operational context. |
| **Back-reference** | A reference from a target or paired record toward the original record. |
| **Reciprocal pair** | Two records whose type-specific fields are expected to reference each other. |
| **Resolved reference** | A reference for which a target was found in the correct domain and, where known, has the expected type. |
| **Dangling reference** | A non-sentinel reference whose target is absent from the selected domain. |

A reference should be modeled with its source field, domain, serialized value, expected target type, and resolution result. The integer or string alone is not sufficient.

## Reference model

A useful logical model is:

```text
Reference (
    source-record
    source-field
    domain-or-selector
    serialized-identifier
    expected-target-type
    resolution-state
)
```

This is documentation terminology, not an MSTS serialized block. It prevents several common category errors:

- interpreting a zero-based track-item ID as a one-based track-node index;
- resolving a road item in the rail database because its selector was discarded;
- treating a shape index as the physical position of a `TrackShape` record in a file;
- replacing an unresolved filename with a parser default;
- assuming two equal integers from different files identify the same entity.

## Reference families

### Intra-collection indices

These select another entry in the same containing structure:

- path-node `from-pdp` selects a `TrackPDP` in the same `.pat` file;
- `next-main-node` and `next-siding-node` select nodes in the same `TrPathNodes` collection;
- shape primitives, vertices, states, matrices, and materials refer to indexed arrays in the same `.s` file;
- a consist entry UID is local metadata and is not its formation position.

The containing file and collection are part of the domain. Preserve the original index even when it is out of range.

### Database-local references

The rail TDB and road RDB each have their own node and item spaces:

- track-node links are one-based in the examined implementations;
- track-item IDs are zero-based positions in the containing `TrItemTable`;
- vector-node `TrItemRef` entries identify items in that same database;
- crossover and platform/siding endpoint fields identify other items in the same table.

A track-item ID has no meaning without the owning database. TDB item 12 and RDB item 12 are unrelated unless another record explicitly connects them.

### Selector-qualified references

World records commonly use:

```text
TrItemId ( database-selector item-id )
```

In the independently examined editor behavior, selector `0` chooses the rail TDB and selector `1` chooses the road RDB. The second value is then a zero-based item ID in the selected database. Preserve both values as one reference; never discard the selector after resolution.

The expected target type depends on the containing world object. A signal ordinarily selects a rail `SignalItem`, while a level crossing can select rail and road `LevelCrItem` records. A numerically valid item of the wrong type is still a type mismatch.

### External numeric contracts

Section and shape IDs in `tsection.dat` are numeric keys shared across files. They are not inferred from record order. TDB vector sections, world track objects, and shape paths must resolve them against the applicable global or route table.

These IDs are installation/content contracts. Renumbering them requires coordinated updates to every consumer and can require database rebuilds. A table bound large enough to contain an ID does not prove that a record with that ID exists.

### Filename and basename references

String and filesystem references specialize this model through [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

Route, activity, service, traffic, consist, vehicle, shape, texture, and sound files connect through strings. Resolution can depend on:

- the referring file's content family and directory;
- an implied extension;
- route-local versus installation-wide roots;
- the route `.trk` `FileName` basename;
- platform case sensitivity and slash conventions;
- producer-specific override directories;
- seasonal, weather, cab, interior, or alternative-texture context.

Retain the raw string separately from any resolved path. A path found by one implementation's fallback rules is implementation behavior, not automatically the original MSTS lookup contract.

### Spatial references

Some relationships are established or checked through coordinates rather than a serialized ID. Path points are resolved onto the track graph by location, and redundant TDB location forms should resolve to the same track position. Spatial proximity does not create identity: retain the source record and report the match method and tolerance.

See [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]] for location tuple forms and normalization.

## Index bases and sentinels

Do not infer an index base from the value range alone. Known recurring conventions include:

| Domain | Base or sentinel | Evidence boundary |
| --- | --- | --- |
| TDB/RDB track nodes | One-based; zero reserved in examined implementations | Broadly corroborated implementation behavior. |
| TDB/RDB track items | Zero-based | Corroborated by item IDs, table positions, and cross-file links. |
| Path points and path nodes | Zero-based | Derived implementation and observed-format evidence. |
| Path next-node links | `0xFFFFFFFF` means no next node | Shared FTS/Open Rails lineage; preserve the raw unsigned value. |
| Shape arrays | Generally zero-based indexed collections | Implementation evidence; validate each array and field separately. |
| `tsection.dat` section/shape IDs | Explicit numeric keys, not file positions | Implementation, community, and content evidence. |
| World object UID | Tile-local key, not a collection position | Cross-file identity evidence. |

A sentinel is not an out-of-range error. Conversely, an out-of-range value must not be silently converted into a sentinel. Signed and unsigned runtime representations can display the same bit pattern differently, so preserve the serialized numeric token or bits.

## Counted collections

Many STF blocks begin with a number followed by repeated child records. That leading value is not universally a record count.

Examples include:

- `TrackNodes` and `TrItemTable`, where implementations use the value as a collection count;
- path `TrackPDPs` and `TrPathNodes`, which carry declared counts;
- shape arrays and primitive collections;
- signal units and sign-face lists;
- `TrackSections` and `TrackShapes`, whose leading values can act as bounds or allocation markers rather than actual cardinalities;
- dynamic-track collections, where producer interpretations of the leading value differ.

For every counted block, record separately:

1. the raw declared value;
2. the actual child records in source order;
3. unknown children or skipped blocks;
4. duplicate explicit IDs;
5. the schema's best-supported interpretation of the leading value;
6. any discrepancy diagnosed by validation.

Do not rewrite a stale count, bound, or capacity merely because actual children can be counted. Repair is a separate, explicit operation.

## Order and duplicates

Collection order can be semantic even when entries also have IDs. Examples include:

- vehicle order in a consist;
- section order within a track-shape path;
- trigger, stream, and command order in sound definitions;
- service and timetable order in traffic files;
- main and siding path traversal;
- repeated world `TrItemId` links;
- shape arrays whose indices are consumed elsewhere;
- repeated `JNodePosn` records.

Do not convert an ordered sequence into a map unless the schema proves order irrelevant and duplicate keys invalid. Even then, a preservation representation should retain malformed duplicates and source order for diagnostics and round trips.

Absent, empty, and zero-count collections are distinct source states. An implementation-generated empty list must not erase whether the original block was absent.

## Ownership and reciprocity

A reference does not necessarily imply ownership. Keep these relationships distinct:

- a TDB vector node owns track items through `TrItemRef` membership;
- a world object can reference those items without owning their table entries;
- a path point refers spatially to the track network but is not a world object or TDB item;
- a service references reusable path and consist files without embedding their complete schemas;
- a shape references textures, while the texture remains a separate asset.

Some structures impose reciprocal relationships:

- crossover members identify one another;
- platform and siding endpoint items identify their opposite endpoint;
- graph pins should connect compatible node ends;
- world platform/siding objects reference both endpoint items.

Validate each direction independently. If only one backlink exists, retain both records and report an asymmetric relationship. Do not manufacture the missing backlink during ordinary parsing.

## Graphs

TDB/RDB networks, path nodes, and operational dependencies form different graph types. For each graph, document:

- node identity domain and index base;
- directed versus undirected edges;
- allowed edge cardinality;
- sentinel and termination rules;
- ownership of edge records;
- whether cycles, branches, disconnected components, or unreachable nodes are valid;
- cross-file edges and their lookup context.

A graph can be structurally parseable but operationally unusable. Validation should distinguish malformed indices, missing targets, type mismatches, asymmetric links, unreachable records, and domain-specific policy warnings.

## Resolution states

Use explicit states instead of reducing every reference to found or missing:

| State | Meaning |
| --- | --- |
| **Absent** | The optional reference field was not serialized. |
| **Sentinel** | A serialized reserved value explicitly means no target or termination. |
| **Resolved** | A target exists in the selected domain and has the expected type. |
| **Resolved with mismatch** | A target exists but its type, owner, reciprocal link, or associated metadata disagrees. |
| **Dangling** | The selected domain is known but no target exists at the serialized identifier. |
| **Ambiguous** | More than one target is possible under the applicable lookup rules. |
| **Unsupported domain** | The selector or reference form is preserved but not understood. |
| **Unavailable context** | Resolution cannot be attempted because a required file, table, or content root is unavailable. |

These states describe static analysis. They do not predict whether MSTS ignores, repairs, or rejects the reference.

## Validation

A reference validator should:

1. identify the source record and exact serialized field;
2. determine the reference family, domain, index base, and sentinel rules;
3. retain the raw value before resolution;
4. resolve against the correct owning collection or lookup context;
5. check target type, cardinality, ownership, order, and reciprocal constraints separately;
6. distinguish missing context from a genuinely dangling target;
7. report discrepancies without renumbering, sorting, deduplicating, or deleting records;
8. reserve runtime acceptance and editor-repair claims for controlled experiments.

## Preservation rules

- Preserve declared counts and actual child collections independently.
- Preserve record order, duplicate IDs, repeated links, unknown children, and empty blocks.
- Keep every selector with its identifier and every identifier with its domain.
- Preserve sentinel bit patterns and numeric spelling.
- Do not infer IDs from file order when records carry explicit keys.
- Do not compact sparse tables or renumber entries without rewriting every dependent reference.
- Keep raw filename references separate from resolved paths and fallback results.
- Preserve unresolved, ambiguous, mistyped, and asymmetric references for inspection.
- Treat validation and repair as separate operations.

## Open questions

- Identify the exact semantics of every leading collection value that implementations variously treat as a count, bound, or capacity.
- Confirm original MSTS behavior for duplicate explicit IDs, stale counts, sparse tables, and unexpected repeated records.
- Establish original filename case, extension inference, and fallback precedence across content families.
- Confirm selector domains beyond the well-corroborated rail/road `TrItemId` cases.
- Determine MSTS and editor handling of dangling, wrong-type, asymmetric, and cyclic references.
- Document whether producer tools preserve or normalize sentinel spelling, duplicate records, and collection order.

## Sources

- [[Kuju structured file format|MSTS-Kuju-Format]]: counted-block syntax, unknown records, and text/binary preservation.
- [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]]: identity domains, spatial references, and raw/runtime separation.
- [[Track database|MSTS-Track-Database]]: one-based nodes, zero-based items, ownership, reciprocal pairs, and TDB/RDB selectors.
- [[Track sections|MSTS-Track-Sections]]: explicit section/shape IDs, table bounds, ordered paths, and compatibility contracts.
- [[World files|MSTS-World-Files]]: selector-qualified item links, repeated references, and object/item relationships.
- [[Path files|MSTS-Path-Files]]: collection-local indices, graph links, and `0xFFFFFFFF` sentinels.
- [[Shape files|MSTS-Shape-Files]]: indexed arrays, hierarchy links, and order-sensitive geometry.
- [[Activity files|MSTS-Activity-Files]], [[service files|MSTS-Service-Files]], [[traffic files|MSTS-Traffic-Files]], and [[consist files|MSTS-Consist-Files]]: filename references, ordered operational data, and reusable-content boundaries.
