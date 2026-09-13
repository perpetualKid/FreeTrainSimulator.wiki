# Terrain files (`.t` and `.raw`)

MSTS stores route terrain as bundles under a route's `TILES/` directory. A bundle normally combines a structured-binary `.t` descriptor with a raw elevation grid and, when needed, a raw flag grid. The descriptor also assigns terrain shaders and textures to patches and can carry per-corner water heights. Distant terrain may use the same family under `LO_TILES/` at a coarser resolution.

Terrain is separate from the placed objects in [[world files|MSTS-World-Files]]. Both use the same route grid, but their filenames encode tile location differently. Terrain textures are ACE assets normally resolved from `TERRTEX/`; sky and water presentation belong to [[environment files|MSTS-Environment-Files]].

This first edition combines observed original-route content, primary-era authoring notes, the independent TSRE5 implementation, and the derived FTS/Open Rails lineage. The meanings of `_e.raw`, `_n.raw`, alternate-sample buffers, several patch fields, and most flag bits remain unresolved.

Terrain flag grids and descriptor option words follow the preservation and interpretation rules in [[MSTS flags, selectors, and enumerations|MSTS-Flags-Selectors-and-Enumerations]].

**On this page**

- **Bundle:** [Files and location](#files-and-location) · [Encoded tile names](#encoded-tile-names) · [Serialization](#serialization)
- **Descriptor:** [Top-level structure](#top-level-structure) · [Sample metadata](#sample-metadata) · [Shaders](#shaders) · [Patch sets](#patch-sets) · [Water heights](#water-heights)
- **Raw data:** [Elevation (`_y.raw`)](#elevation-_yraw) · [Flags (`_f.raw`)](#flags-_fraw) · [Other companions](#other-companions)
- **Preservation:** [Relationships](#relationships) · [Observed variants](#observed-variants) · [Preservation rules](#preservation-rules) · [Open questions](#open-questions) · [Sources](#sources)

## Files and location

A terrain bundle can contain:

| File | Role | Current evidence |
| --- | --- | --- |
| `<tile>.t` | Tile metadata, sample-buffer references, shaders, patch records, and optional water heights | Observed content and two implementation lineages. |
| `<tile>_y.raw` | Unsigned elevation samples interpreted through the descriptor's floor and scale | Observed content and two implementation lineages. |
| `<tile>_f.raw` | Per-sample flags; bit `0x04` is used to suppress terrain vertices | Observed in some tiles; two implementation lineages agree on the bit. |
| `<tile>_e.raw` | Buffer named by `terrain_sample_ebuffer` | Common in shipped-route observations; semantics unresolved. |
| `<tile>_n.raw` | Buffer named by `terrain_sample_nbuffer` | Common in shipped-route observations; semantics unresolved. |

The `.t` descriptor is the authority for sample count, spacing, elevation conversion, and named companion buffers. Do not infer a raw file's dimensions or meaning from its suffix alone. Keep raw samples, descriptor scales, and derived elevations separate according to [[MSTS units and numeric values|MSTS-Units-and-Numeric-Values]].

## Encoded tile names

Terrain basenames are compact spatial keys such as `-11cc0604`; they are not signed decimal coordinates like `w-011283+014482.w`. The examined implementations generate the key by recursively subdividing an initial route-grid square into quadrants and emitting two bits per level. The leading character and number of hexadecimal digits indicate the zoom level.

Ordinary high-resolution terrain commonly uses a leading hyphen followed by eight hexadecimal digits. Other zoom levels can use different lengths or a leading underscore. A preservation tool should retain the original basename and separately store any decoded `(tile X, tile Z, zoom)` values. It should not rename a bundle merely because it can generate an equivalent key.

Terrain basenames and world filenames address the same route grid through different encodings. See [[MSTS coordinates and identity|MSTS-Coordinates-and-Identity]] for the shared tile terminology and the distinction between filename-derived and explicitly serialized locations.

## Serialization

The `.t` descriptor uses the SIMISA structured-binary representation described in [[Kuju structured file format|MSTS-Kuju-Format]]. Original-route observations commonly carry a `SIMISA...JINX0t6b` header. Its binary tokens map to names such as `terrain`, `terrain_samples`, `terrain_shaders`, and `terrain_patches`.

The `.raw` companions are headerless binary grids. They are not structured binary and must be interpreted using the owning `.t` descriptor.

Representation detection must come from file bytes, not the `.t` extension. Preserve the original envelope, token order, unknown blocks, and raw companion bytes when lossless rewriting is required.

## Top-level structure

A logical outline of the descriptor is:

```text
terrain (
    terrain_errthreshold_scale ( value )
    terrain_water_height_offset ( south-west south-east north-east north-west )
    terrain_alwaysselect_maxdist ( value )
    terrain_samples ( ... )
    terrain_shaders ( count ... )
    terrain_patches ( count ... )
)
```

| Record | Role | Evidence status |
| --- | --- | --- |
| `terrain_errthreshold_scale` | Scalar associated with terrain error/level-of-detail selection | Name and storage are corroborated; exact MSTS behavior is unresolved. |
| `terrain_water_height_offset` | Four floating-point corner heights | Independent and derived implementation agreement. |
| `terrain_alwaysselect_maxdist` | Distance-related scalar | Name and storage are corroborated; units and original behavior remain unresolved. |
| `terrain_samples` | Grid dimensions, elevation conversion, and companion filenames | Broadly corroborated. |
| `terrain_shaders` | Counted material/shader definitions containing texture slots and UV calculations | Broadly corroborated. |
| `terrain_patches` | Counted patch-set hierarchy and per-patch data | Broadly corroborated; several scalar meanings remain provisional. |

Top-level order shown here is descriptive, not a requirement. Preserve unknown or repeated blocks and their original ordering.

## Sample metadata

The sample block contains the following known token vocabulary:

```text
terrain_samples (
    terrain_nsamples ( integer )
    terrain_sample_rotation ( float )
    terrain_sample_floor ( float )
    terrain_sample_scale ( float )
    terrain_sample_size ( float )
    terrain_sample_fbuffer ( filename )
    terrain_sample_ybuffer ( filename )
    terrain_sample_ebuffer ( filename )
    terrain_sample_nbuffer ( filename )
    ...
)
```

| Record | Working meaning |
| --- | --- |
| `terrain_nsamples` | Number of stored samples on each side of the square grid. |
| `terrain_sample_rotation` | Serialized grid-rotation value; zero is the standard value checked by the derived validator. Preserve non-zero values without normalization. |
| `terrain_sample_floor` | Elevation represented by raw sample value zero. Implementations treat it as metres. |
| `terrain_sample_scale` | Elevation increment per raw integer unit. Implementations treat it as metres per unit. |
| `terrain_sample_size` | Horizontal spacing between samples. Implementations treat it as metres. |
| `terrain_sample_*buffer` | Filename of a companion sample buffer. Preserve spelling and case rather than synthesizing it from the tile basename. |

FTS/Open Rails also identifies `terrain_sample_asbuffer`, while TSRE5 retains an alternate-sample payload under the corresponding binary token. Another token immediately following this family is not understood in the examined derived parser. These payloads must be retained as opaque data until their layout and purpose are established.

For common high-resolution tiles, `terrain_nsamples` is 256 and `terrain_sample_size` is 8, giving $256 \times 8 = 2048$ metres across the ordinary world tile. Derived validators commonly expect 64 samples at 256 metres for low-resolution terrain, producing a 16,384-metre tile. Those are compatibility expectations, not a complete inventory of legal MSTS zoom levels.

## Shaders

`terrain_shaders` is a counted collection of `terrain_shader` records. Each shader has a name and commonly contains:

- a counted `terrain_texslots` collection;
- one or more `terrain_texslot` records containing an ACE filename and two integer values;
- a counted `terrain_uvcalcs` collection;
- `terrain_uvcalc` records containing four numeric values.

Patch records select a shader by index. Texture slots then identify assets normally found under the route's `TERRTEX/` directory. A shader can refer to more than one texture, for example a base texture and a detail or microtexture. The complete shader-mode vocabulary, slot flags, UV calculation semantics, and lookup precedence remain incomplete.

The primary-era terrain-texture note says terrain textures should be square and tileable, gives 128 by 128 and 256 by 256 pixels as examples, and explains that they are designed to be rotated or flipped without visible joins. That describes authoring intent; it does not establish a restriction on every ACE file accepted by MSTS.

## Patch sets

The patch hierarchy is logically:

```text
terrain_patches ( patch-set-count
    terrain_patchsets (...)
        terrain_patchset (
            terrain_patchset_distance ( integer )
            terrain_patchset_npatches ( integer )
            terrain_patchset_patches (
                terrain_patchset_patch ( ... )
                ...
            )
        )
)
```

`terrain_patchset_npatches` gives the number of patches along one side. A common high-resolution tile has $16 \times 16 = 256$ patches, each covering 128 by 128 metres and containing 16 by 16 sample intervals.

The examined implementations read each patch as:

1. an integer flag field;
2. six floating-point geometry or center values;
3. one integer shader/material index;
4. six floating-point texture-transform values;
5. one floating-point error-bias value.

This is the serialized type sequence, not a complete semantic specification. Independent editor behavior supports the shader index and six-value affine texture transform. It also uses patch flag bit `0x01` to suppress drawing and a group of higher bits when enabling water, but these are implementation interpretations and do not yet constitute a full original-MSTS flag map. Preserve every raw scalar and flag bit.

## Water heights

`terrain_water_height_offset` carries four floating-point values. The independent TSRE5 implementation labels their serialized order south-west, south-east, north-east, north-west and interpolates them across the tile. Patch flags determine where water surfaces are drawn; the selected environment file supplies the layered water textures, offsets, wave settings, and shader animation.

This division is important: terrain metadata controls tile-local water extent and height, while the `.env` file controls its visual layers. Neither should be flattened into the other during conversion.

## Elevation (`_y.raw`)

The `_y.raw` file is a headerless `terrain_nsamples` by `terrain_nsamples` grid of little-endian unsigned 16-bit integers. The derived reader traverses Z rows from north to south and X samples from west to east; TSRE5 independently reads each value as `low-byte + 256 * high-byte`.

For a raw value $r$, implementations calculate elevation as:

$$
h = \text{terrain\_sample\_floor} + r \times \text{terrain\_sample\_scale}
$$

where the implementations interpret $h$, floor, and scale in metres. A 256 by 256 grid occupies $256^2 \times 2 = 131{,}072$ bytes. File length should be checked against descriptor dimensions, but unexpected trailing or short data should be diagnosed and preserved rather than silently padded or truncated.

## Flags (`_f.raw`)

The `_f.raw` file is a headerless grid of one byte per sample. Its expected dimensions come from `terrain_nsamples`; a 256 by 256 grid therefore occupies 65,536 bytes.

FTS/Open Rails and TSRE5 both interpret bit `0x04` as suppressing a terrain vertex. Editors use this to create terrain gaps, commonly around tunnels or other openings. The meaning of every other bit is unresolved. Preserve the full byte for every sample rather than converting the file to a Boolean mask.

The flag file is optional in the examined loaders. Absence and an all-zero serialized file are distinct states and should remain distinguishable.

## Other companions

Original-route observations include `_e.raw` and `_n.raw` files for many tiles. Their filenames correspond to `terrain_sample_ebuffer` and `terrain_sample_nbuffer`, but the examined FTS/Open Rails tools classify both as unused and compute normals from elevations. Their names alone are insufficient to call `_n.raw` a normal grid or `_e.raw` an error grid as established fact.

Preserve these files byte-for-byte, retain their descriptor references, and record dimensions and value distributions separately from semantic interpretation. Do not delete them because a later renderer can operate without them.

## Relationships

```mermaid
flowchart LR
    TRK[route .trk] --> TILES[TILES / LO_TILES]
    TILES --> T[.t descriptor]
    T --> Y[_y.raw elevation]
    T --> F[_f.raw flags]
    T --> EN[_e.raw / _n.raw]
    T --> ACE[TERRTEX ACE textures]
    T --> ENV[environment water appearance]
    WORLD[world .w objects] -->|same route grid| T
```

- The route `.trk` establishes route identity and environment selections but does not contain terrain samples.
- World `.w` files place objects on the same grid. Their signed-decimal filenames and terrain's encoded basenames are separate naming schemes.
- Terrain shaders reference [[ACE textures|MSTS-Texture-Files]] under route terrain-texture lookup rules.
- Environment files supply sky and layered water textures from `ENVFILES/TEXTURES/`.
- Route Editor operations can change both terrain samples and adjacent object relationships. The primary-era track-and-terrain note says saves recalculate terrain values and documents deforming terrain to selected track or road pieces.

## Observed variants

Observed route content demonstrates that companion sets vary: some tiles have only `.t` and `_y.raw`; some add `_f.raw`; original shipped-route collections commonly add `_e.raw` and `_n.raw`. Case also varies among route folders and filenames.

Implementations expose multiple zoom levels and both `TILES/` and `LO_TILES/`. The usual 2 km, 256-sample high-resolution tile should therefore not be hard-coded as the only bundle shape. Sample count, sample size, basename zoom, patch count, and referenced buffers form one consistency group and should be retained together.

## Preservation rules

- Treat the `.t` descriptor and every referenced companion as one bundle without requiring every known suffix.
- Detect the `.t` representation from its SIMISA envelope and parse structured binary by token ID.
- Preserve the encoded basename, zoom, original path case, and every explicit companion filename.
- Retain top-level block order, counted collection order, repeated records, unknown tokens, and trailing payloads.
- Preserve raw floor, scale, sample size, patch fields, shader indices, flags, and water heights even when decoded values are also stored.
- Keep `_f.raw` bytes, not only the currently understood `0x04` bit.
- Keep `_e.raw`, `_n.raw`, and alternate-sample data opaque until independently identified.
- Do not regenerate terrain textures, elevation quantization, normals, patch transforms, or water flags merely to satisfy one implementation's defaults.
- Diagnose missing references and inconsistent lengths without deleting the referring record or orphaned file.

## Open questions

- Publish a verified inverse mapping between every terrain basename zoom and the world tile coordinates it covers.
- Determine the original purpose and exact layout of `_e.raw`, `_n.raw`, `terrain_sample_asbuffer`, and the unresolved neighboring binary token.
- Establish the complete patch flag map, water-enable bits, and original editor defaults.
- Name all six pre-shader patch floats, all six texture-transform floats, and the final error-bias value from independent evidence.
- Confirm legal sample counts, sample sizes, patch counts, rotations, and low-resolution tile dimensions across original and community routes.
- Determine shader names, texture-slot flags, UV calculation modes, and terrain texture lookup precedence.
- Establish how MSTS handles missing, short, long, or mismatched raw companion files.
- Compare Route Editor save/recalculation behavior without making such experiments a prerequisite for documenting observed structures.

## Sources

- *Microsoft Train Simulator Mapbuilding Hints and Tips: Laying Track and Terrain*, recorded in the [[MSTS research source register|MSTS-Research-Sources]]: primary-era Route Editor workflow evidence; publisher and distribution provenance remain unverified.
- *How to Create Terrain Textures*, recorded in the source register: primary-era texture-authoring guidance; publisher and distribution provenance remain unverified.
- Observed original MSTS route content: `.t`, `_y.raw`, `_f.raw`, `_e.raw`, and `_n.raw` bundle variants. Private corpus locations are intentionally omitted.
- FTS [`TerrainFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainFile.cs), [`Terrain.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Models/Terrain.cs), [`TerrainAltitudeFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainAltitudeFile.cs), [`TerrainFlagsFile.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/Orts.Formats/Msts/Files/TerrainFlagsFile.cs), and [`TileHelper.cs`](https://github.com/perpetualKid/FreeTrainSimulator/blob/development/Source/FreeTrainSimulator.Common/Position/TileHelper.cs): derived structure, sample, raw-grid, and filename evidence.
- TSRE5 [`TFile.cpp`](https://github.com/GokuMK/TSRE5/blob/master/TFile.cpp), [`TFile.h`](https://github.com/GokuMK/TSRE5/blob/master/TFile.h), and [`Terrain.cpp`](https://github.com/GokuMK/TSRE5/blob/master/Terrain.cpp): independent descriptor, patch, elevation, flag, water, and authoring evidence.
- [[World files|MSTS-World-Files]], [[texture files|MSTS-Texture-Files]], and [[environment files|MSTS-Environment-Files]]: adjacent schemas and cross-file relationships.