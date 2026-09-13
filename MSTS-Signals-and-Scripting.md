# MSTS signals and signal scripting

Microsoft Train Simulator signaling is a route subsystem spread across configuration, scripts, shapes, world placement, and the track database. No single file is a complete signal definition:

- `sigcfg.dat` defines light resources, signal types, visual states, aspects, and signal shapes;
- `sigscr.dat`, or a producer-named equivalent, contains the logic for named signal types;
- `.s` files provide the animated model and named subobjects;
- world `.w` files place a signal shape and enable selected subobjects;
- the route `.tdb` locates operational signal heads on the track graph and stores route links.

This page documents original MSTS structures, observed content, and later implementation evidence separately. Signal rules are route- and railway-specific; names and examples are not universal aspect standards.

Signal functions, aspects, states, draw states, and option flags use the shared [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]] model. Resolve script, shape, texture, and sound names using their owning contexts as described in [[MSTS names and resource lookup|MSTS-Names-and-Resource-Lookup]].

**On this page**

- **Architecture:** [Files and relationships](#files-and-relationships) · [`sigcfg.dat`](#signal-configuration-sigcfgdat) · [Signal shapes](#signal-shapes)
- **Logic:** [Signal scripts](#signal-scripts) · [State and draw state](#state-and-draw-state) · [Observed functions and operators](#observed-functions-and-operators)
- **Integration:** [World and TDB links](#world-and-tdb-links) · [Observed variants](#observed-variants) · [Preservation](#preservation-requirements)
- **Research:** [Implementation boundaries](#implementation-boundaries) · [Open questions](#open-questions) · [Sources](#sources)

## Files and relationships

The common route-level arrangement is:

```text
<route>/
|-- sigcfg.dat          signal types, aspects, lights, and shapes
|-- sigscr.dat          signal logic; producers can use another basename
|-- SHAPES/
|   `-- <signal>.s      animated signal model and subobjects
|-- TEXTURES/
|   `-- <signal>.ace    shape and lamp textures
|-- WORLD/
|   `-- w...w           placed Signal objects
`-- <route>.tdb         SignalItem records and track/junction relationships
```

Global and route-local `sigcfg.dat` and `sigscr.dat` files all occur in preserved content. Their lookup, replacement, and fallback precedence must be documented per consumer; do not flatten global and route definitions into one collection during preservation.

The observed SCE files demonstrate Unicode SIMISA structured text for `sigcfg.dat` and ordinary text with C-like syntax for its producer-named signal script file. As with other MSTS extensions, the filename alone must not be used to infer encoding.

## Signal configuration (`sigcfg.dat`)

The observed configuration is a sequence of top-level counted collections rather than one route-object root:

```text
LightTextures ( texture-count
    LightTex ( texture-id "texture.ace" u0 v0 u1 v1 )
)
LightsTab ( colour-count
    LightsTabEntry ( colour-id colour ( alpha red green blue ) )
)
SignalTypes ( type-count
    SignalType ( "type-name" ... )
)
SignalShapes ( shape-count
    SignalShape ( "shape.s" "description" ... )
)
```

Collection counts and record order are serialized data. Preserve both even when a reader can infer the number of child records.

### Light resources

`LightTextures` maps an identifier to an ACE filename and four numeric texture-coordinate values. `LightsTab` maps another identifier to a four-component `colour` value. The observed signal types reference these identifiers rather than repeating texture names and colors.

The exact coordinate convention and color component interpretation should remain attached to raw values until corroborated across original documentation and multiple producers. In the observed corpus, the first color component is consistently written as 255, which is compatible with an alpha-first interpretation but does not alone prove it.

### Signal types

A `SignalType` names one logical head type. Records observed within signal types include:

| Record | Observed role |
| --- | --- |
| `SignalFnType` | Functional category. Observed values include `NORMAL`, `DISTANCE`, `SHUNTING`, `REPEATER`, and `INFO`. |
| `SignalLightTex` | Selects a `LightTex` identifier. |
| `SigFlashDuration` | Two timing values used by types with flashing draw states; exact phase semantics require stronger evidence. |
| `SignalLights` / `SignalLight` | Defines indexed lamps using a color identifier, `Position`, `Radius`, and optional flags. |
| `SignalDrawStates` / `SignalDrawState` | Defines indexed visual states and the lamps or semaphore position active in each state. |
| `DrawLights` / `DrawLight` | Selects one or more local lamp indices; an individual selection can carry `SignalFlags ( FLASHING )`. |
| `SemaphoreInfo` | Supplies a numeric parameter for semaphore types; its exact physical meaning remains unresolved. |
| `SignalFlags` | Type or light flags. Observed values include `SEMAPHORE` and `SEMAPHORE_CHANGE`. |
| `SignalAspects` / `SignalAspect` | Maps named operational aspects to draw-state identifiers and optional speed records. |
| `SignalNumClearAhead` | Declares a look-ahead-related value; its complete original MSTS semantics remain unresolved. |

Observed aspect names include `STOP`, `STOP_AND_PROCEED`, `RESTRICTING`, `APPROACH_1`, `APPROACH_2`, `APPROACH_3`, `CLEAR_1`, and `CLEAR_2`. Some `SignalAspect` records carry `SpeedMPH`; absence of a speed record must remain distinct from an explicit zero.

Identifiers such as `a_...`, `b_...`, and `c_...` form separate reference spaces in observed files. Preserve them as opaque identifiers. Their prefixes and numeric suffixes are not established field semantics.

## Signal shapes

Each `SignalShape` associates an `.s` filename and display description with a counted `SignalSubObjs` collection:

```text
SignalShape ( "signal.s" "description"
    SignalSubObjs ( subobject-count
        SignalSubObj ( index "matrix-name" "description"
            SigSubType ( SIGNAL_HEAD )
            SigSubSType ( "type-name" )
            SignalFlags ( OPTIONAL JN_LINK )
            SigSubJnLinkIf ( 1 2 )
        )
    )
)
```

The subobject index is the index selected by a world `SignalUnit`. The following subobject categories occur in the observed route:

- `SIGNAL_HEAD`: an operational head whose `SigSubSType` selects a `SignalType`;
- `NUMBER_PLATE` and `GRADIENT_PLATE`: feature subobjects exposed to signal logic;
- `DECOR`: non-operational visible structure;
- `USER1` through `USER4`: producer-defined features interpreted by scripts.

Observed `SignalFlags` include `DEFAULT`, `OPTIONAL`, and `JN_LINK`. `SigSubJnLinkIf` occurs on signal heads, but the two numeric values and their interaction with `JN_LINK` need primary-source confirmation. Preserve unknown categories, flags, repeated matrix names, and original subobject order.

## Signal scripts

Signal scripts use a C-like language but are not C source files. A script begins with `SCRIPT` and a name; its statements continue until the next `SCRIPT` declaration or end of file. The observed files do not wrap each script in a mandatory outer brace block.

```text
SCRIPT example_name
extern float block_state ();
extern float def_draw_state ();
extern float state;
extern float draw_state;

if (block_state() !=# 0)
{
    state = 0;
}
draw_state = def_draw_state(state);
```

The language includes comments, `extern float` declarations, local `float` variables, assignment, arithmetic, function calls, `if`/`else`, braces, and semicolon-terminated statements. Observed boolean operators include `!`, `&&`, and `||`. Observed comparison operators include `==#`, `!=#`, `<#`, `>#`, `<=#`, and `>=#`; these spellings must not be normalized to C operators in preserved source.

### State and draw state

Scripts commonly assign two externally supplied variables:

- `state` is the operational aspect state exposed to signaling logic;
- `draw_state` selects a visual state declared by the corresponding `SignalType`.

They are related but not interchangeable. One script can select a special `draw_state` for the same operational `state`, for example when optional shape features alter the displayed indication. `def_draw_state(state)` is commonly used to obtain the configured default mapping.

The exact numeric mapping is type-dependent. Do not publish a universal table that equates every integer with one aspect solely from one route's scripts.

### Observed functions and operators

The following functions occur in the observed SCE script set:

| Function | Safely documented observation |
| --- | --- |
| `block_state()` | Returns a value tested for block or junction obstruction. The complete value table is not established here. |
| `route_set()` | Returns a value used to decide whether a route is set for the signal. |
| `this_sig_lr(value)` | Queries information associated with the current signal; observed selectors include 0, 3, and 4. |
| `next_sig_lr(value)` | Queries a signal ahead; observed selectors include 0, 3, and 4. |
| `def_draw_state(value)` | Maps an operational state to a configured draw state. |
| `sig_feature(value)` | Reads configured subobject features; observed selectors include 4, 6, 7, 8, and 9. |
| `dist_multi_sig_mr(...)` | Occurs in distance-signal logic. Its parameters and return semantics remain unresolved. |

`state`, `draw_state`, and `enabled` occur as external variables. `BLOCK_JN_OBSTRUCTED` occurs as a named constant in observed route content. Later implementations expose additional named constants and functions; their presence in Open Rails or FTS does not establish original MSTS support.

The logical association between a `SignalType` and a `SCRIPT` is name-based. Observed files contain case differences such as `UK_4_Aspect` and `UK_4_ASPECT`; preserve exact spelling and case even where Windows-era consumers appear to match names without case sensitivity.

## World and TDB links

The complete placed signal crosses three schemas:

1. `sigcfg.dat` defines a `SignalShape`, its indexed subobjects, and each head's `SigSubSType`.
2. A world `Signal` selects the shape filename, enables subobjects through `SignalSubObj`, and writes one `SignalUnit` for each operational head.
3. Each `SignalUnit` carries a database selector and item ID. Ordinary rail heads select database 0 and a TDB `SignalItem`.
4. The TDB `SignalItem` stores position, facing, rotation, signal subtype, and optional `TrSignalDir` junction links.
5. The signal subtype should agree with the selected shape head's `SigSubSType` and identify the logical signal type whose script computes `state` and `draw_state`.

One world signal shape can therefore represent several operational heads. Enabled decorative or feature subobjects do not automatically receive TDB items. See [[world signal objects|MSTS-World-Files#signal-objects]] and [[TDB signal items|MSTS-Track-Database#signal-items]] for their complete local records.

## Observed variants

The SCE mixed-content corpus contains one Unicode structured-text `sigcfg.dat` with 49 light textures, four color-table entries, 66 signal types, and 34 signal shapes. Its producer-named script file contains 68 `SCRIPT` declarations covering color-light, searchlight, ground, route-indicator, theatre, banner-repeater, semaphore, track-start, and home-indicator roles.

The wider preserved corpus contains both global and route-local signal configuration and script files, uppercase and lowercase filenames, conventional and producer-prefixed script basenames, and Open Rails-specific override directories. These observations establish producer diversity, not universal lookup precedence.

## Preservation requirements

- Preserve the SIMISA envelope, text encoding, comments, record order, declared counts, identifier spelling, and case.
- Preserve unknown signal types, functions, aspects, flags, script functions, selectors, and numeric states.
- Keep `state`, `draw_state`, aspect names, draw-state IDs, lamp indices, and shape-subobject indices as distinct domains.
- Do not renumber shape subobjects without coordinated changes to world `SignalUnit` records and the model hierarchy.
- Do not merge global, route-local, and Open Rails override files unless the source precedence is recorded separately.
- Preserve missing script/type/shape references as diagnosable unresolved links; do not silently substitute a default.
- Keep original MSTS records separate from later implementation extensions and producer conventions.

## Implementation boundaries

FTS and Open Rails are one derived parser/runtime lineage for evidence purposes. Their accepted function set, constants, fallback behavior, diagnostics, and extensions describe those implementations, not automatically the original MSTS language.

TSRE5 independently corroborates the broad relationship among signal configuration, shape subobjects, world `SignalUnit` records, and TDB `SignalItem` records. Its editing defaults and repair behavior remain implementation evidence.

The SCE files are observed community content. They establish that the documented structures and producer variants occur, but do not by themselves prove which fields are mandatory or how every MSTS release handles malformed data.

## Open questions

- What is the complete original `sigcfg.dat` grammar, including every flag and optional record?
- How are global and route-local configuration and scripts selected, combined, or replaced by MSTS?
- How does a producer-named script file become associated with its configuration?
- What are the exact units and semantics of `SigFlashDuration`, `SemaphoreInfo`, lamp `Position`/`Radius`, and aspect speed records?
- What are the complete `SignalFnType`, aspect, subobject-type, and flag vocabularies?
- What do all selectors for `this_sig_lr`, `next_sig_lr`, `sig_feature`, and distance functions mean?
- What is the complete script grammar, precedence table, runtime value model, and error behavior?
- Are signal type and script names always matched case-insensitively in original MSTS?
- What are the two values of `SigSubJnLinkIf` and the unresolved fields in TDB `TrSignalDir`?
- Which records and behaviors are original MSTS, producer conventions, or later Open Rails extensions?

## Sources

- Joseph Hoevet, *A Guide to Programming Signals for Microsoft Train Simulator, Part 1: Language Reference* (20 pages) and *Part 2: Programming Guide* (28 pages): community technical references for the script language and programming patterns. Public preservation locations and page-level evidence mapping remain research tasks; see the [[source register|MSTS-Research-Sources]].
- Preserved Train Simulator authoring notes, *How to Make Signal Config and Script Files* and *How to Make Signals*: primary-era technical material with publisher and distribution provenance still unresolved.
- Stephen Dearne (SDTrains), [*A TDB Primer*, v1.2](https://archive.org/download/ukts-archive-files-22001-23000/UKTS_22427_UKTS_22427_TDBPrimer_V1.2.zip/TDB%20Primer%20v1.2.pdf), especially pages 36-45 for community observations of signal repair and TDB rebuilding.
- SCE mixed-content corpus: observed `sigcfg.dat` and producer-named signal script file; private source location omitted.
- [[Track database signal items|MSTS-Track-Database#signal-items]], [[world signal objects|MSTS-World-Files#signal-objects]], and [[shape files|MSTS-Shape-Files]]: related schemas and implementation evidence.