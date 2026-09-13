# MSTS Route Editor marker files (`.mkr`)

A route marker file places labelled guide flags at geographic positions in the Route Editor. Route builders use those flags to visualize a surveyed railway alignment, stations, and landmarks while laying track. Markers are optional authoring aids: they are not world objects, path nodes, or TDB track items.

**On this page**

- **File:** [Location and envelope](#location-and-envelope) · [Marker records](#marker-records)
- **Coordinates:** [Geographic conversion](#geographic-conversion) · [Editor behavior](#editor-behavior)
- **Handling:** [Validation and preservation](#validation-and-preservation) · [Evidence and open questions](#evidence-and-open-questions)

## Location and envelope

The primary-era authoring note names the file from the `FileName` value in the route's `.trk` file and places it in the route root:

```text
ROUTES/<route>/<FileName>.trk
ROUTES/<route>/<FileName>.mkr
```

The file is optional. The note says that when it is absent, the Route Editor draws no marker flags.

The documented format is Unicode structured text with this exact first line:

```text
SIMISA@@@@@@@@@@JINX0I0t______
```

The character after `0` is an uppercase `I`, not a lowercase `l` or the digit `1`. No enclosing root or declared count follows the envelope; zero or more `Marker` records occur directly at the top level.

## Marker records

The complete record documented by the primary note is:

```text
Marker ( longitude latitude label category )
```

| Position | Meaning | Documented domain |
| ---: | --- | --- |
| 1 | Longitude. | Geographic longitude in decimal degrees. |
| 2 | Latitude. | Geographic latitude in decimal degrees. |
| 3 | Display label. | Quoted string when it contains spaces; quotes may be omitted for a single token. |
| 4 | Flag category. | Integer `0`, `1`, or `2`. |

A minimal synthetic example is:

```text
SIMISA@@@@@@@@@@JINX0I0t______

Marker ( -1.2500 52.5000 "Central Station" 2 )
```

The category chooses one of three visually different flags. The note proposes track, stations, and other landmarks merely as a possible user convention; it does not assign fixed semantics to categories `0`, `1`, and `2`. Preserve the numeric category rather than replacing it with an inferred feature type.

There is no declared marker count. Record order and duplicate coordinates or labels may carry authoring intent and should survive round trips.

## Geographic conversion

The serialized coordinates are longitude first and latitude second, in decimal degrees. They are not MSTS tile/local coordinates and are not radians.

TSRE5 independently corroborates the positional order: [`CoordsMkr.cpp`](https://github.com/GokuMK/TSRE5/blob/master/CoordsMkr.cpp) reads longitude, latitude, string, and category in that sequence. It then passes latitude and longitude to [`GeoCoordinates.cpp`](https://github.com/GokuMK/TSRE5/blob/master/GeoCoordinates.cpp), whose MSTS converter changes degrees to radians internally and projects the geographic position through the Interrupted Goode Homolosine coordinate space before deriving a precise MSTS tile coordinate.

The final editor position has:

```text
tile X, tile Z
local X = fractional X * 2048 - 1024
local Z = fractional Z * 2048 - 1024
```

This conversion is derived editor state. A lossless source model should retain the original longitude and latitude lexemes and may cache projected coordinates separately. Replacing source coordinates with a projected round trip risks precision loss and can obscure which projection or route settings were used.

TSRE5 also supports a separate route projection extension and imports `.kml` and `.gpx` files. Those are TSRE5 authoring features, not evidence that original MSTS `.mkr` files use another coordinate system.

## Editor behavior

The primary note says each record causes a labelled flag to be drawn at the requested position. The marker file helps guide track placement over extracted terrain, especially the first pieces of a real-world alignment.

The route's `.trk` `FileName` value controls the conventional `.mkr` basename; it is not necessarily the route directory name or display name. See [[route definition|MSTS-Route-Definition]] and [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

TSRE5 searches the route root for all `.mkr`, `.kml`, and `.gpx` files, prefers the case-insensitive `<route FileName>.mkr` key when it loaded successfully, and otherwise selects the first entry from its map. This multi-file fallback is implementation behavior and should not be attributed to the original Route Editor without an experiment.

Markers do not establish track topology or create placed scenery. Compare the route-coordinate domains in [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]], the graph and items in [[track databases|MSTS-Track-Database]], and placed records in [[world files|MSTS-World-Files]].

## Validation and preservation

A validator can report:

1. A file whose first line does not match the documented marker envelope.
2. A `Marker` record that does not contain exactly four values under the documented profile.
3. Longitude outside $[-180, 180]$ or latitude outside $[-90, 90]$, while retaining the record.
4. A non-integer category or a value outside `0`, `1`, and `2` as an unknown variant.
5. An empty label, malformed quoted string, non-finite coordinate, or projection failure.
6. A conventional basename that differs from the route `.trk` `FileName` value.
7. Duplicate records as a warning only; duplicates are not proven invalid.

Lossless handling should retain the exact envelope, source encoding and BOM, marker order, duplicate records, raw coordinate lexemes, quoting style, label text, category value, unknown top-level records, comments, and malformed-but-recoverable records. Do not sort markers, infer category meanings, rewrite decimal degrees as radians, or replace geographic source values with tile/local coordinates on load.

## Evidence and open questions

The purpose, optionality, naming rule, Unicode envelope, record layout, coordinate order and unit, label quoting, and category domain come from the preserved primary-era note *How to Create Marker Files*. Its publisher, author, date, and distribution provenance remain unverified. TSRE5 [`CoordsMkr.cpp`](https://github.com/GokuMK/TSRE5/blob/master/CoordsMkr.cpp), [`GeoCoordinates.cpp`](https://github.com/GokuMK/TSRE5/blob/master/GeoCoordinates.cpp), and [`Route.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Route.cpp) provide independent implementation evidence for parsing, conversion, and file selection. No dedicated `.mkr` parser was found in the examined FTS/Open Rails runtime sources.

Still unresolved:

- original Route Editor behavior for malformed records, unknown categories, duplicates, and out-of-range coordinates;
- accepted Unicode variants, BOM requirements, comments, and unknown top-level records;
- visual appearance and any fixed intended meaning of each category flag;
- coordinate precision retained by the original editor and its behavior at projection interruptions or tile boundaries;
- whether original tools accept a marker file whose basename differs from `.trk` `FileName`;
- whether any original producer writes binary or compressed marker variants.