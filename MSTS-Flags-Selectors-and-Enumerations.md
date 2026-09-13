# MSTS flags, selectors, and enumerations

MSTS content uses integers, hexadecimal words, empty marker blocks, and strings to represent symbolic choices. Depending on the consuming field, a value can be an independent set of flags, a packed record combining several subfields, a selector that chooses another interpretation domain, an enumeration with one active member, a boolean-like switch, or an opaque producer value. Similar lexical forms do not make these categories interchangeable.

This page defines shared terminology and preservation rules for symbolic values. File-specific pages remain authoritative for each field's known bits, members, combinations, and behavior.

**On this page**

- **Model:** [Terminology](#terminology) · [Symbolic-value model](#symbolic-value-model) · [Representation and domain](#representation-and-domain)
- **Categories:** [Flags and masks](#flags-and-masks) · [Packed fields](#packed-fields) · [Enumerations](#enumerations) · [Selectors](#selectors) · [Boolean-like values](#boolean-like-values)
- **Use and preservation:** [Unknown and conflicting meanings](#unknown-and-conflicting-meanings) · [Editing symbolic values](#editing-symbolic-values) · [Validation](#validation) · [Preservation rules](#preservation-rules)

## Terminology

| Term | Meaning |
| --- | --- |
| **Symbolic value** | A serialized number, string, or marker whose primary meaning is a state, category, option, or selection rather than a measured quantity. |
| **Flag** | One independently testable bit or named marker. Multiple flags can be active together unless the field defines a conflict. |
| **Bit mask** | The numeric value used to isolate one flag or packed subfield. |
| **Flag word** | A serialized integer interpreted as a set of flags, possibly with unknown or reserved bits. |
| **Packed field** | One integer whose disjoint bit ranges or conditions encode more than one semantic value. |
| **Enumeration** | A field that selects one member from a field-specific set of symbolic values. |
| **Selector** | A value that chooses the domain, representation, resource, or interpretation used by another value or record. |
| **Boolean-like value** | A field interpreted as enabled/disabled by an implementation, without necessarily proving that its serialized domain contains only two legal values. |
| **Marker block** | Presence of an empty or payload-free named block that selects a state, such as a unit or feature marker. |
| **Known mask** | The union of bits whose meanings are supported for a particular field and evidence context. |
| **Unknown bits** | Serialized set bits outside the currently supported known mask. Unknown does not mean unused. |
| **Reserved value** | A value documented or inferred as unavailable for ordinary members. It remains distinct from an unknown value or a reference sentinel. |

## Symbolic-value model

A useful logical model is:

```text
SymbolicValue (
    source-field
    raw-token-or-bits
    storage-width-and-signedness
    symbolic-category
    interpretation-domain
    known-members-or-bits
    unknown-bits-or-value
    evidence-and-producer
    presence-state
)
```

This is documentation terminology, not an MSTS serialized block. It prevents several common category errors:

- decoding a packed word as a set of independent booleans;
- treating an unknown enumeration member as the implementation's default member;
- discarding a database selector after resolving its companion item ID;
- clearing bits not exposed by an editor;
- converting an empty selector block into numeric `1`;
- assuming every nonzero boolean-like value has identical MSTS behavior;
- applying labels from one field to an equal integer in another field.

The source field and interpretation domain are essential. For example, `0x00000002` has unrelated meanings in world collision flags, track-item metadata, path-node state, and shape options.

## Representation and domain

Symbolic values occur in several serialized forms:

| Form | Examples | Preservation concern |
| --- | --- | --- |
| Hexadecimal integer | World `StaticFlags`, track-item flags, path flags | Preserve raw width, bits, and lexical base where possible. |
| Decimal integer | Activity mode, season/weather values, subtype values | Do not assume the field is a quantity or zero-based index. |
| Numeric packed field | Speedpost subtype, options, train class, and unit selection | Preserve the complete word and field-dependent payload arity. |
| String member | Signal function, aspect, subobject type, sound trigger mode | Preserve spelling, case, and unknown names. |
| Empty marker block | Route unit selectors, consist `Flip`, feature-presence tokens | Presence can carry the meaning; absence is not an explicit false value. |
| Record-token choice | Alternative child block names selecting variants | Preserve the chosen token and any producer-specific spelling. |

The lexical representation is governed by [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]]. References, index domains, and selector-qualified targets are governed by [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]]. This page governs the symbolic interpretation layered on those values.

## Flags and masks

A flag word contains independently meaningful bits only where field-specific evidence establishes that independence. Known examples include:

- world-object `StaticFlags`, for which implementations expose rendering, shadow, animation, terrain-object, or resource-selection behavior while the complete original map remains unresolved;
- `CollideFlags`, where TSRE5 uses mask `0x2` when selecting collision behavior;
- level-crossing flags, where implementations test invisibility and a combined silent-crossing convention;
- TDB signal flags, where TSRE5 preserves a hexadecimal word and changes individual junction, plate, or user-subobject bits;
- terrain sample and patch flags, where only selected bits currently have corroborated meanings;
- shape, descriptor, texture, and material option words with incomplete bit maps.

The implementation evidence is useful but does not make every observed bit name an original MSTS specification. A complete flag definition requires, at minimum:

1. source field and containing record;
2. storage width and signedness where known;
3. mask and bit numbering convention;
4. behavior when set and clear;
5. valid combinations and conflicts;
6. producer or version scope;
7. evidence provenance.

When only a combined mask is understood, document the combination without inventing meanings for each constituent bit. For example, a runtime can recognize `(flags & 0x6) == 0x6` without proving separate names for bits `0x2` and `0x4`.

## Packed fields

Some values mix flags, an enumeration, and an encoded quantity or affect the shape of following data. Treating them as ordinary flag sets loses structure.

### Path-node flags

In the FTS/Open Rails lineage, a `TrPathNode` word is interpreted as a lower 16-bit node-state field plus an upper 16-bit wait value. Several lower-bit labels remain provisional or conflicting. Preserve the complete 32-bit word before extracting either part; do not rewrite the upper half from a runtime duration unless the original packing and unit are established.

### Speedpost data

`SpeedpostTrItemData` uses low bits for subtype and other bits for optional display, unit, train-class, and formatting choices. The active combination also changes the number and interpretation of following values. TSRE5 retains the observed arity and edits selected bits in place, which independently supports a packed-field model.

A reader must therefore preserve:

- the original complete word;
- the original number and order of following values;
- decoded subtype and options as derived views;
- bits not consumed by the current subtype;
- contradictory or unsupported combinations.

### Mixed flag and reference records

Records such as platform/siding endpoint data and world `TrItemId` tuples can place a flag word next to an ID or selector. Keep the fields typed separately. A bit pattern is not a reference merely because it is serialized beside one.

## Enumerations

An enumeration selects one member from a field-specific domain. Recurring forms include:

- numeric path point or activity state values;
- speedpost subtype bits inside a packed field;
- season and weather values used to select route environment entries;
- signal function, subobject, aspect, and draw-state names;
- sound trigger, command, curve, and selection-mode names;
- shape, texture, and surface-format codes.

Do not assume that an implementation enum is complete. Source code often uses a catch-all, zero initialization, or language default when an unknown member is encountered. Preserve the raw member separately from any mapped enum value and represent an unsupported member explicitly.

String enumerations require the same care as numeric ones. Case-insensitive comparison by a parser does not authorize rewriting the source case, spelling, historical misspelling, or producer extension.

## Selectors

Selectors choose another domain or interpretation. Keep the selector attached to what it selects.

| Selector family | Example | Boundary |
| --- | --- | --- |
| Reference-domain selector | World `TrItemId ( database-selector item-id )` | Selector `0` and `1` choose rail and road item domains in independently examined editor behavior. The pair remains one typed reference. |
| Mapping-key selector | Season plus weather selecting one `.env` entry | Preserve both keys, the mapping entry, and the referenced filename separately. |
| Unit or display selector | Route milepost unit marker or speedpost unit bit | Affects interpretation or display; it does not necessarily convert the stored companion value. |
| Variant selector | Shape alternative-texture flags or cab night/light choices | Lookup behavior depends on consuming context and remains partly unresolved. |
| Mode selector | Activity, signal, sound, or renderer mode | Selects behavior rather than another collection. |

Numeric reference selectors remain part of the reference model, while resource and variant selectors can also influence [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]]. A selector value must not be discarded after its target or behavior has been resolved.

## Boolean-like values

MSTS content represents on/off states through numeric values, flags, marker blocks, or token choice. Keep these forms distinct:

- an empty `Flip ( )` block records presence, not numeric true;
- a single flag bit can be enabled while neighboring unknown bits remain set;
- a numeric field can be treated as zero/nonzero by one implementation while retaining additional observed values;
- paired marker blocks such as miles/kilometres can create duplicate or conflicting source states;
- omission can invoke a parser or runtime default rather than explicit false.

Document accepted values and conflict precedence per field. Do not normalize a boolean-like value to `0` or `1` unless the writer is intentionally producing a new canonical file rather than preserving source representation.

## Unknown and conflicting meanings

Use explicit interpretation states:

| State | Meaning |
| --- | --- |
| **Known** | The member or mask has supported semantics for the stated producer and evidence scope. |
| **Partially known** | Only part of a packed field or combined mask is understood. |
| **Conflicting** | Sources assign different meanings to the same value or bit. |
| **Unknown** | The value is preserved but no supported meaning is assigned. |
| **Unsupported extension** | The member is recognized as belonging to another producer or version but is not interpreted here. |
| **Invalid combination** | Individual members are known, but their combination violates a supported field rule. |

Unknown is not equivalent to false, reserved, invalid, or ignored by MSTS. Likewise, a label found in one implementation is implementation evidence, not proof of the original name or behavior.

## Editing symbolic values

An editor that changes one known flag should use a mask-preserving update:

$$
v_{new} = (v_{raw} \mathbin{\&} \mathord{\sim}m) \mathbin{|} b
$$

where $m$ covers only the bits intentionally edited and $b$ contains their replacement values. Unknown bits outside $m$ remain unchanged.

For packed fields, editing can also require adding, removing, or reinterpreting following values. Preserve the original arity until the requested edit requires a schema-supported transition. Never rebuild a packed field solely from the subset exposed by a user interface.

For string enumerations, retain the original token when no edit is requested. If an unknown member is edited into a known member, record that as a semantic change rather than a formatting normalization.

## Validation

A symbolic-value validator should:

1. identify the source field, storage form, width, and interpretation domain;
2. retain the raw token or bits before decoding;
3. distinguish flag word, packed field, enumeration, selector, boolean-like value, and marker presence;
4. apply only masks and members supported for that field and evidence scope;
5. calculate and report unknown bits without clearing them;
6. validate mutually exclusive members, required combinations, and payload arity separately;
7. retain selectors while validating their selected domains or resources;
8. distinguish unknown values from invalid combinations and unsupported extensions;
9. diagnose duplicate or conflicting marker blocks without choosing one silently;
10. reserve original MSTS acceptance, rejection, and rewrite claims for observed content or controlled experiments.

## Preservation rules

- Preserve the raw word or token, lexical base, width, signedness, spelling, and source order where available.
- Preserve unknown and reserved bits even when known bits are edited.
- Keep decoded flags and enum members as derived views of the source value.
- Keep selectors attached to the value, domain, mapping, or resource they select.
- Preserve packed-field arity and following values, including unsupported combinations.
- Keep marker presence, absence, duplication, and conflict distinct from numeric booleans.
- Do not coerce unknown enumeration members to a language or parser default.
- Do not transfer symbolic labels between fields merely because their numeric values match.
- Treat validation, normalization, and repair as separate operations.

## Open questions

- Establish complete original bit maps for world, TDB/RDB, terrain, shape, texture, pickup, crossing, and route fields.
- Confirm storage widths and signedness for text and structured-binary variants of each symbolic field.
- Resolve path point validity values, path-node bits, and wait-value packing against original content and MSTS editors.
- Determine original conflict precedence for duplicate marker blocks and mutually exclusive flag combinations.
- Separate original signal, activity, sound, and rendering enum members from later producer extensions.
- Record which editors preserve unknown bits and which reconstruct words from exposed controls.
- Test original MSTS behavior for unknown enum members, high bits, zero, all-bits-set values, and invalid packed-field arity.

## Sources

- [[MSTS references, collections, and graphs|MSTS-References-Collections-and-Graphs]]: selectors, reference domains, sentinels, and resolution states.
- [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]]: lexical base, signedness, raw numeric values, and dimensionless fields.
- [FTS path reader](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/PathFile.cs): derived path flag parsing and explicitly provisional labels.
- [TSRE5 `ParserX.cpp`](https://github.com/GokuMK/TSRE5/blob/master/ParserX.cpp), [`WorldObj.cpp`](https://github.com/GokuMK/TSRE5/blob/master/WorldObj.cpp), and [`TRitem.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TRitem.cpp): independent hexadecimal parsing, fixed-width writing, mask-preserving edits, and packed speedpost handling.
- [[Track database|MSTS-Track-Database]], [[world files|MSTS-World-Files]], and [[path files|MSTS-Path-Files]]: field-specific numeric flag and packed-field evidence.
- [[Signals and signal scripting|MSTS-Signals-and-Scripting]], [[environment files|MSTS-Environment-Files]], [[shape files|MSTS-Shape-Files]], [[texture files|MSTS-Texture-Files]], and [[terrain files|MSTS-Terrain-Files]]: string enumerations, selectors, options, and unresolved symbolic values.