# MSTS track types (`ttype.dat`)

`ttype.dat` is an ordered catalog of track-sound types. Each entry gives a display label and two sound-management (`.sms`) resources. Track sound-region records select entries numerically; they do not copy the label or sound filenames into the track database.

This page documents the recovered structure and cross-file contract. It does not treat the current FTS/Open Rails parser as a complete statement of original MSTS behavior.

**On this page**

- **File:** [Location and encoding](#location-and-encoding) · [Grammar](#grammar)
- **Meaning:** [Track-type entries](#track-type-entries) · [Numeric selection](#numeric-selection)
- **Compatibility:** [Open Rails extensions](#open-rails-extensions) · [Validation and preservation](#validation-and-preservation)

## Location and encoding

The examined implementations load `ttype.dat` as a Kuju structured-text file with a SIMISA envelope. The catalog is associated with a route's track sounds. Exact original MSTS lookup and precedence between route and installation-wide copies remain unverified; preservation tools should record the file actually selected rather than infer a universal overlay rule.

See [[Kuju structured file format|MSTS-Kuju-Format]] for envelope and text-token rules and [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]] for the distinction between serialized names and resolved resources.

## Grammar

The recovered text structure is count-led and has no named outer block:

```text
ttype-file = declared-track-type-count
             *( TrackType ( label inside-sms outside-sms *unknown-value ) )
```

A minimal schematic example is:

```text
SIMISA@@@@@@@@@@JINX0t1t______

2
TrackType ( "ordinary" "inside.sms" "outside.sms" )
TrackType ( "special"  "inside2.sms" "outside2.sms" )
```

The strings are examples, not standard names.

The FTS/Open Rails parser decrements the declared count for each `TrackType`, warns about missing entries, and skips entries beyond the count. TSRE5 independently reads repeated `TrackType` tuples and assigns IDs in encounter order, but does not expose the same count check in the examined loader. These are implementation behaviors. Preserve both the declared value and every source entry even when they disagree.

## Track-type entries

Each `TrackType` begins with three positional strings:

| Position | Value | Interpretation | Evidence |
| ---: | --- | --- | --- |
| 1 | `label` | Human-readable or editor-facing track-type name. | Derived and independent implementations. |
| 2 | `inside-sms` | Sound-management resource used for the inside listening context in the examined runtime. | Derived implementation. |
| 3 | `outside-sms` | Sound-management resource used for the outside listening context in the examined runtime. | Derived implementation. |

The FTS/Open Rails reader skips any remaining values in the block. That tolerance does not prove that original MSTS defines additional positions, but a lossless reader must retain them.

The `.sms` names are resource references, not embedded sound definitions. Their scripts and referenced WAV files are covered by [[MSTS sound assets|MSTS-Sound-Files]]. Preserve original spelling, quoting, separators, extension, and case even when lookup succeeds through a normalized path.

## Numeric selection

Track-type identity is positional in the examined implementations:

- TSRE5 assigns IDs starting at zero in `TrackType` encounter order.
- World `SoundregionTrackType` and the second value of TDB `TrItemSRData` carry a numeric track-type value.
- TSRE5 checks that a world sound region and its linked TDB item use the same value.

This supports a zero-based catalog-index interpretation for those implementations. It does not establish how original MSTS handles out-of-range values, duplicate labels, count mismatches, or reordered entries.

Reordering the catalog can therefore change the meaning of existing numeric selectors without changing those selectors. Treat entry order as referentially significant. Labels are not proven unique keys and must not be used to silently renumber the catalog.

The world and TDB sound-region schemas remain separate:

```text
ttype.dat entry order
        |
        +--> world SoundregionTrackType
        `--> TDB TrItemSRData value 2
```

See [[world sound regions|MSTS-World-Files#sound-region-objects]] and [[TDB sound-region items|MSTS-Track-Database#sound-region-items]].

## Open Rails extensions

Open Rails adds route-definition selectors that refer to numbers in `ttype.dat`:

| `.trk` field | Derived interpretation |
| --- | --- |
| `ORTSSwitchSMSNumber` | Track-type number used for switch sounds. |
| `ORTSCurveSMSNumber` | Track-type number used for curve sounds. |
| `ORTSCurveSwitchSMSNumber` | Track-type number used where curve and switch conditions coincide. |

These fields are Open Rails extensions, default to `-1` in the examined implementation, and are not original `ttype.dat` records. Keep them in the route-definition extension layer and preserve unknown or out-of-range numbers.

## Validation and preservation

A validator can report, without destructively repairing:

1. A declared count that differs from the number of serialized `TrackType` blocks.
2. A track-type entry with fewer than three positional strings.
3. A sound-region or Open Rails selector outside the retained entry range.
4. Missing or unresolved `.sms` resources in the owning route/content context.
5. Duplicate labels or duplicate sound pairs as observations, not automatic errors.

A preservation-oriented model should retain:

- the SIMISA envelope and source encoding;
- the declared count separately from actual cardinality;
- entry order and duplicate entries;
- all three strings in raw serialized form;
- trailing or unknown values in each block;
- unresolved and missing resource references;
- numeric selectors separately from resolved entries;
- the distinction between absent, empty, and explicit values.

Do not sort by label, deduplicate sound pairs, replace numeric selectors with labels, or discard an entry because its `.sms` file is missing.

## Evidence and open questions

The field tuple and count behavior are derived from FTS/Open Rails [`TrackTypesFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TrackTypesFile.cs) and [`Track.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Track.cs). TSRE5 [`SoundList.cpp`](https://github.com/GokuMK/TSRE5/blob/master/SoundList.cpp) independently corroborates the three-string tuple and encounter-order IDs. The route selectors are documented by the FTS/Open Rails route reader and runtime lineage.

Still unresolved:

- original MSTS file-location precedence and fallback behavior;
- original handling of count mismatches, malformed tuples, and missing `.sms` files;
- precise original inside/outside camera or listener rules;
- whether labels have any original runtime significance;
- whether additional positional values occur in original or producer-specific content.
