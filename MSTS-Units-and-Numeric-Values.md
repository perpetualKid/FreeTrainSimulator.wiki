# MSTS units and numeric values

MSTS content uses integers, floating-point values, hexadecimal words, and numbers with unit suffixes. Their meaning is supplied by the consuming field: the same lexical number can be a distance, angle, time, count, index, selector, bit field, colour, probability, scale, or opaque value. There is no universal default unit for an unsuffixed MSTS number.

This page defines shared terminology for documenting and preserving numeric values. File-specific pages remain authoritative for each field's quantity, accepted forms, implied unit, range, and behavior.

**On this page**

- **Representation:** [Numeric-value model](#numeric-value-model) · [Serialized forms](#serialized-forms) · [Explicit and implied units](#explicit-and-implied-units)
- **Semantics:** [Quantity families](#quantity-families) · [Angles and transforms](#angles-and-transforms) · [Time and schedules](#time-and-schedules) · [Dimensionless values](#dimensionless-values)
- **Use and preservation:** [Conversion and precision](#conversion-and-precision) · [Presence and defaults](#presence-and-defaults) · [Validation](#validation) · [Preservation rules](#preservation-rules)

## Terminology

| Term | Meaning |
| --- | --- |
| **Raw numeric token** | The source spelling of one numeric value, including sign, decimal or exponent notation, suffix, and hexadecimal digits where applicable. |
| **Lexical form** | The serialized representation category, such as decimal integer, decimal real, scientific notation, or hexadecimal word. |
| **Quantity** | The field-specific semantic kind measured or represented, such as distance, speed, angle, count, colour, or flags. |
| **Explicit unit** | A unit suffix serialized with the number, such as `m`, `ft`, `mph`, or `kN`. |
| **Implied unit** | The unit assigned to an unsuffixed value by the field's schema or by a particular implementation. |
| **Normalized value** | A value converted to a chosen comparison or runtime unit. It is derived data and does not replace the raw token. |
| **Conversion provenance** | The schema rule, implementation, document, observation, or experiment that justifies a unit interpretation or conversion. |
| **Numeric state** | Whether a value was absent, explicitly empty, serialized as zero, defaulted, inferred, invalid, or successfully parsed. |
| **Tolerance** | A documented bound used when comparing derived numeric values; it is not a license to rewrite source values. |

## Numeric-value model

A useful logical model is:

```text
NumericValue (
    raw-token
    lexical-form
    parsed-number-or-bits
    schema-quantity
    explicit-unit
    implied-unit
    normalized-value
    numeric-state
    conversion-provenance
)
```

This is documentation terminology, not an MSTS serialized block. The layers prevent several category errors:

- treating every unsuffixed distance as metres because one parser does so;
- rewriting `60mph` as `26.8224` and losing the author's chosen unit and spelling;
- interpreting a hexadecimal flag word as an ordinary count;
- confusing a field omitted from the file with an explicit zero;
- presenting an implementation's internal unit as the serialized MSTS unit;
- comparing rounded runtime floats when exact source integers or bit patterns are available.

The schema quantity must be known before a suffix can be interpreted safely. For example, `m` can mean metres in a distance field or minutes in a time field. A generic suffix dictionary without field context is therefore insufficient.

## Serialized forms

Text STF content examined by FTS/Open Rails and TSRE5 supports signed decimal numbers, fractional values, and scientific notation. Dedicated readers also consume unsigned decimal and hexadecimal values. Examples of lexical distinctions worth retaining include:

```text
1
+1
1.0
1e0
001
-0
00ABCDEF
1.5km
```

These tokens can produce equal runtime numbers while carrying different source representation. Do not infer a hexadecimal value merely from the presence of letters unless the field's grammar expects hexadecimal input. Conversely, do not serialize a flags or colour field as decimal just because an implementation stores it in an integer.

Structured-binary files store typed numeric payloads rather than the original text spelling. Preserve the original payload type and bits where known. Converting binary integers or floats to text and back can alter width, signedness, precision, NaN payloads, or producer-specific formatting.

FTS/Open Rails parse unit suffixes attached to the numeric token. Their parser explicitly avoids treating a following token as a separated suffix because that token can instead be another field value. TSRE5 also reads a suffix directly after the number. This is implementation evidence for attached suffixes, not proof that every MSTS field accepts every suffix.

## Explicit and implied units

An explicit suffix and an implied default answer different questions:

- `10m` states a source unit explicitly, if `m` is valid for that field;
- `10` requires the field schema to supply a unit, scale, or dimensionless interpretation;
- a parser's chosen default documents that parser's behavior, not necessarily MSTS's original contract;
- an editor can write a preferred unit even when it accepts several input units.

FTS/Open Rails expose separate expected-unit categories for cases with different unsuffixed defaults. Examples include seconds, minutes, or hours for time; metres per second or miles per hour for speed; pounds per square inch or inches of mercury for pressure; and litres or cubic feet for volume. That design is strong evidence that defaults are field-dependent.

Record accepted suffixes at the field level. A parser-wide list can include compatibility aliases, misspellings, extension-only quantities, or suffixes unused by original MSTS content. For example, FTS/Open Rails accept several spellings for kilometres per hour and identify `kmh` as an MSTS-compatible misspelling, while later Open Rails revisions add quantity categories beyond the older shared parser. Such behavior must retain its implementation provenance.

## Quantity families

The following families recur across documented schemas. The table describes documentation categories, not a universal suffix grammar.

| Quantity family | Recurring contexts | Important boundary |
| --- | --- | --- |
| Distance and position | Tile-local coordinates, track lengths and radii, object dimensions, clearances, camera positions | Many fields are metres in examined implementations, but terrain samples and some vehicle dimensions have their own scales or accepted suffixes. |
| Area and volume | Frontal area, tender and tank capacity, transfer regions | Unsuffixed defaults can be imperial or metric depending on the field. |
| Mass and mass rate | Vehicle mass, fuel and consumption records | Distinguish metric tonnes, UK/US tons, kilograms, pounds, and rates. |
| Speed and acceleration | Route limits, timetable speeds, vehicle limits, service records | Unsuffixed speed defaults differ between fields and implementations; selectors can also control display or route conventions. |
| Force, power, energy, and resistance | Couplers, tractive effort, brakes, engine performance | Derived implementations normalize to internal units; source suffix and original quantity must remain available. |
| Pressure and pressure rate | Brake and steam systems | PSI- and inHg-default parser categories show that no single pressure default is safe. |
| Current, voltage, and frequency | Electric locomotives, route electrification, controls | A bare number needs its field definition; frequency may be expressed as hertz, revolutions per second, or revolutions per minute. |
| Temperature | Engine and environment-related records | Absolute temperature and temperature difference require different conversions because offsets apply only to absolute values. |
| Terrain sample value | `_y.raw` sample plus descriptor floor and scale | The raw sample is not itself an elevation in metres; interpretation uses the containing terrain descriptor. |

Suffix case, aliases, accepted compounds, and internal target units are parser behavior unless primary or observed-content evidence establishes a broader MSTS rule.

Vehicle `Mass` illustrates the source/runtime distinction: the recovered authoring guide prescribes explicit metric tonnes with `t`, while FTS accepts bare values as kilograms and normalizes suffixed values. `InertiaTensor ( Box ( ... ) )` contains box dimensions, not direct inertia components. See [[vehicle dimensions, mass, and balance|MSTS-Vehicles-Rolling-Stock#dimensions-mass-and-balance]] and its inertia section before applying unit conversions.

Legacy coupling `Stiffness` uses an N/m reader in FTS, while advanced `ORTSTensionStiffness` / `ORTSCompressionStiffness` use force readers. Similar names do not make them dimensionally interchangeable. Historical damping prose and observed suffix spellings also need separate provenance; see [[legacy coupling and spring records|MSTS-Vehicles-Rolling-Stock#legacy-coupling-and-spring-records]].

Brake pressure defaults depend on both block owner and selected system: examined FTS air-wagon pressure/rates default to PSI/PSI per second, vacuum-wagon counterparts to inHg/inHg per second, while controller readers use PSI categories. Reservoir capacities use volume readers, and volume ratios/control positions are dimensionless. See [[pneumatic brake records|MSTS-Vehicles-Rolling-Stock#pneumatic-pressures-rates-and-reservoirs]]; internal property names alone cannot identify source units or gauge/absolute reference.

Diesel fuel consumption fields carry an implicit per-hour denominator but use volume tokens in the examined FTS reader; `gal` is US gallons there, while the historical guide only says gallons. Gearbox speed arrays use an MPH-default reader, unlike generic locomotive `MaxVelocity` (m/s default). See [[diesel fuel records|MSTS-Vehicles-Rolling-Stock#diesel-fuel-records]] and [[gear records|MSTS-Vehicles-Rolling-Stock#diesel-transmission-and-gear-records]]; do not generalize defaults across similarly named fields.

Electric `MaxCurrent` uses amperes in the guide/example and examined FTS current reader. Route `MaxLineVoltage` is consumed as volts by FTS's supply script, but its legacy route reader uses plain numeric parsing, not the generic voltage-suffix category. Current display scaling, nominal route voltage, and physical input power are not interchangeable source quantities; see [[electric performance and supply|MSTS-Vehicles-Rolling-Stock#electric-performance-current-and-route-supply]].

Steam cylinder dimensions illustrate another source/reader mismatch: the guide describes inches, but FTS's generic distance reader defaults bare values to metres. Boiler volume uses a cubic-foot-default reader, pressure a PSI-default reader, and engine tender/shovel mass fields a kilogram-default mass reader despite guide pound quantities. Historical `MaxBoilerOutput` (lb/h) and `CoalBurnage` (lb/hp/h) are rates, not power or stored mass; source consumption is not established by similarly named derived properties. See [[steam boiler, fire, and water|MSTS-Vehicles-Rolling-Stock#steam-boiler-fire-and-water-records]] and [[cylinder geometry|MSTS-Vehicles-Rolling-Stock#steam-cylinders-regulator-and-cutoff]].

Steam `ExhaustLimit`, `SafetyValvesSteamUsage`, and vacuum ejector usage are mass-flow quantities in the historical guide; FTS specifically reads the small/large vacuum ejector rates with a pounds/hour-default mass-rate category and converts them to internal pounds/second. Do not apply that reader behavior to the other historical fields, for which no explicit handlers were located in the examined steam parser. Injector tuples mix pressure with dimensionless proportions, while injector-size unit evidence differs between the guide's bare integer description and a sample's `mm` suffix. See [[steam auxiliaries and limits|MSTS-Vehicles-Rolling-Stock#steam-auxiliaries-and-operating-limits]].

In `.cvf`, root camera `Position`/`Direction` values are triples in the sample and are read as vectors by FTS; source units/axis conventions remain unresolved. Control `Position` and `Area` are integer panel rectangles, not world coordinates or vehicle dimensions. Pixel layout and `NumFrames` grid interpretation belong to the cab panel/control family; see [[CVF root and view slots|MSTS-Vehicles-Rolling-Stock#cvf-root-and-view-slots]] and [[cab controls|MSTS-Vehicles-Rolling-Stock#cab-view-control-collections]].

## Angles and transforms

Angle units are record-specific. Known examples already differ within the track-section family:

- global curved `TrackSection` angles are documented in degrees;
- route dynamic-track curve angles are documented in radians;
- FTS/Open Rails unit-aware angle parsing normalizes explicit `deg` or `rad` values to radians;
- orientation records such as `QDirection` and `Matrix3x3` are not scalar angles and must not receive scalar-angle conversion.

Axis order, handedness conversion, quaternion equivalence, and matrix layout are separate from angular units. See [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]] for serialized versus runtime coordinate systems.

Preserve full rotations, signs, and component order even when a normalized runtime transform is available. Numerically equivalent quaternions or wrapped angles are not source-equivalent representations.

## Time and schedules

MSTS uses several kinds of time-like values:

- durations and delays;
- clock components such as activity start time;
- absolute or relative timetable values;
- sound trigger and playback timing;
- animation frame rates or cycle parameters;
- rates whose denominator is seconds, minutes, or hours.

Do not normalize all of these into one `Time` type without preserving their grammar. A three-value clock tuple is not the same representation as scalar elapsed seconds, and a rate suffix contains both a numerator quantity and a time denominator.

FTS/Open Rails have distinct unsuffixed defaults for seconds, minutes, and hours. That behavior must be tied to the consuming field. Timetable pages should also distinguish serialized values from values derived by an editor, simulator, or schedule calculation.

In the examined activity/traffic schedules, service starts and stop arrival/departure values are clock seconds from midnight, while activity time events use elapsed seconds in the derived runtime. The header's `StartTime` is a three-component clock tuple. The `.srv` nested stop template is not itself an arrival/departure schedule. See [[traffic schedule time domains|MSTS-Traffic-Files#schedule-fields-and-time-domains]] for evidence, reader differences, and unresolved midnight/sentinel behavior; do not normalize all these records to elapsed time.

## Dimensionless values

Not every number is a physical measurement.

### Counts, indices, and selectors

Counts, bounds, collection indices, IDs, selectors, and sentinels belong to reference or collection domains. Unit conversion is invalid for them even when their lexical form resembles a measurement. See [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]].

### Flags, masks, and colours

Hexadecimal values can represent bit flags, packed colours, selectors, identifiers, or unresolved words. Their semantic category is field-specific. Preserve:

- lexical base and digit spelling where text is retained;
- unsigned width or raw bits where known;
- unknown bits, including bits not exposed by an editor;
- component order for packed colours;
- the distinction between a mask and an enumeration.

Do not convert an unknown hexadecimal word into a list of named flags unless each bit has evidence. Do not discard unknown bits when editing known ones.

### Fractions, percentages, probabilities, and scales

Values named `Efficiency`, `Probability`, `Scale`, `Level`, or similar are not automatically percentages. Possible conventions include $0$ to $1$, $0$ to $100$, arbitrary multipliers, signed controls, or producer-specific ranges. A `%` display in an editor does not prove that the serialized value uses percent units.

Document the raw range, interpreted range, and conversion separately. If the scale is unresolved, preserve the value as dimensionless and mark the interpretation unknown.

### Enumerations and booleans

Numeric enumerations and booleans are symbolic states, not quantities. Retain unknown numeric members rather than coercing them to a default. A parser accepting zero/nonzero as a boolean does not prove that every nonzero value is valid MSTS content.

## Conversion and precision

Normalization is useful for simulation and comparison, but it is a derived operation:

$$
v_{normalized} = v_{parsed} \times factor + offset
$$

Most unit conversions use a factor. Absolute temperature can also require an offset, while temperature differences do not. Terrain elevation uses descriptor-specific floor and scale values rather than a suffix table.

For every conversion, identify:

1. the source field and schema quantity;
2. the raw token or binary payload;
3. the explicit suffix, if any;
4. the implied unit when the suffix is absent;
5. the conversion factor and offset;
6. the normalized target unit;
7. the evidence and implementation version supporting the rule.

Use sufficient precision for the operation and retain the source independently. FTS/Open Rails tests distinguish double-precision and single-precision readers; TSRE5's generic text reader returns a single-precision float. Those implementation choices can produce different rounded values without proving a format disagreement.

Comparisons should use exact equality for integral IDs, counts, masks, and payload bits. For converted floating-point quantities, use an absolute or relative tolerance justified by source precision and the operation. Do not use one route-wide epsilon for coordinates, angles, physics coefficients, and animation values.

## Presence and defaults

Keep these states distinct:

| State | Meaning |
| --- | --- |
| **Absent** | The field or containing block was not serialized. |
| **Present but empty** | The block exists but contains no numeric token. |
| **Explicit zero** | A zero token or zero-valued binary payload was serialized. |
| **Parsed value** | A source number was successfully read, whether or not its semantics are fully known. |
| **Invalid token** | A token was present but could not be parsed under the field's grammar. |
| **Parser default** | A reader supplied a fallback because input was absent or invalid. |
| **Editor default** | An authoring tool inserted a value when creating or saving content. |
| **Runtime default** | A simulator selected behavior without changing the source representation. |
| **Inferred value** | A tool or researcher derived a value from context or related fields. |

A model that stores only the resulting number collapses evidence. For example, absent, empty, invalid, and explicit zero can all become runtime zero in permissive readers. Preserve the source state and attach defaults as derived provenance.

## Validation

A numeric validator should:

1. parse according to the field's expected lexical form and retain the raw representation;
2. identify the schema quantity before interpreting a suffix;
3. check whether the explicit suffix is accepted for that field and producer;
4. apply an implied unit only when supported by field-specific evidence;
5. distinguish integer, unsigned, hexadecimal, floating, enumeration, and bit-field semantics;
6. check finite values, ranges, precision, counts, and masks as separate constraints;
7. compare redundant or converted values with a documented tolerance;
8. report absent, defaulted, inferred, invalid, and unsupported states separately;
9. diagnose unknown suffixes or values without silently deleting them;
10. reserve claims about MSTS acceptance, rejection, or editor rewriting for observed content or controlled experiments.

An implementation that warns about an unknown suffix and continues with factor `1` has not established that the suffix is valid or that the value is unitless. Record both the warning state and the unconverted source.

## Preservation rules

- Preserve raw numeric spelling, sign, precision, exponent form, suffix, and lexical base when the source is textual.
- Preserve binary type, width, signedness, and payload bits when known.
- Keep explicit units separate from field-specific implied units.
- Keep source values separate from normalized, displayed, editor-generated, and runtime values.
- Preserve unknown suffixes, hexadecimal bits, enumeration members, and out-of-range values for diagnostics and round trips.
- Do not replace absent, empty, invalid, or inferred states with an explicit serialized default.
- Do not rewrite equivalent values merely to canonicalize units, angles, coordinates, colours, or numeric formatting.
- Retain conversion provenance and implementation version when behavior is not established as an original MSTS rule.
- Treat validation and repair as separate operations.

## Open questions

- Establish field-level unit and default tables from primary documentation and original content, especially for route, service, traffic, sound, environment, and rolling-stock records.
- Determine original MSTS handling of separated suffixes, unknown suffixes, suffix case, decimal commas, non-finite values, and overflow.
- Identify which compatibility aliases were accepted by MSTS and which were added by later parsers.
- Confirm serialized ranges for probabilities, efficiencies, levels, fuel percentages, weather values, and other dimensionless scales.
- Record producer formatting behavior for signs, exponent notation, hexadecimal width, decimal precision, and negative zero.
- Establish comparison tolerances used by MSTS and its editors for coordinates, angles, track geometry, and physics values.
- Map structured-binary token types to exact integer and floating widths without losing unusual payloads.

## Sources

- [[Kuju structured file format|MSTS-Kuju-Format]]: shared text and binary serialization, tokenization, and field-dependent suffix handling.
- [FTS `STFReader`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Parsers/STFReader.cs) and [numeric parser tests](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Test/Tests.Orts/Formats/Msts/Parsers/StfReaderTests.cs): expected-unit categories, conversion behavior, defaults, diagnostics, and accepted numeric forms.
- [Open Rails `STFReader`](https://github.com/openrails/openrails/blob/master/Source/Orts.Parsers.Msts/STFReader.cs) and [parser tests](https://github.com/openrails/openrails/blob/master/Source/Tests/Orts.Parsers.Msts/StfReader.cs): shared-lineage behavior and later unit-category additions.
- [TSRE5 `ParserX.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ParserX.cpp): independent decimal, exponent, hexadecimal, non-finite, and suffix-conversion behavior.
- [[Track sections|MSTS-Track-Sections]]: degree/radian distinctions and geometric values.
- [[Terrain files|MSTS-Terrain-Files]]: raw sample, floor, scale, spacing, and water-height values.
- [[Vehicles and rolling stock|MSTS-Vehicles-Rolling-Stock]]: broad physical quantity families and uncertain field defaults.
- [[Route definition|MSTS-Route-Definition]], [[track database|MSTS-Track-Database]], [[world files|MSTS-World-Files]], [[environment files|MSTS-Environment-Files]], and [[sound assets|MSTS-Sound-Files]]: selectors, flags, timing, physical values, and unresolved scales.