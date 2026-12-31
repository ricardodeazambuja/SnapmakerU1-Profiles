# Snapmaker U1 Profiles (Snapmaker Orca)

Custom **Snapmaker Orca** user profiles tuned for the **Snapmaker U1** 4-toolhead 3D printer.

## Repository Layout

The directory structure mirrors Snapmaker Orca's `user/default/` folder so new profiles can be added cleanly over time:

```text
SnapmakerU1-Profiles/
├── process/    # Print / process presets (.json + .info)
├── filament/   # Filament presets (future)
├── machine/    # Printer / machine presets (future)
└── install.sh  # Copy or symlink profiles into Snapmaker Orca
```

## Included Profiles

### Process (`process/`)

| Profile | Nozzle | Layer Height | Inherits | Best For |
|---|---:|---:|---|---|
| `0.24mm Fast Multicolor @Snapmaker U1 (0.4 nozzle)` | 0.4 mm | 0.24 mm | `0.24mm Standard @Snapmaker U1 (0.4 nozzle)` | Everyday multicolor prints & figurines — ~2× faster than default with crisp surface detail |
| `0.28mm Fast Multicolor @Snapmaker U1 (0.4 nozzle)` | 0.4 mm | 0.28 mm | `0.28mm Standard @Snapmaker U1 (0.4 nozzle)` | Fastest multicolor draft / decorative prints |
| `0.24mm Fast Multicolor Clean @Snapmaker U1 (0.4 nozzle)` | 0.4 mm | 0.24 mm | `0.24mm Standard @Snapmaker U1 (0.4 nozzle)` | Same as above, fewer stray color blobs (see [below](#clean-variants-fewer-color-blobs-still-no-tower)) |
| `0.28mm Fast Multicolor Clean @Snapmaker U1 (0.4 nozzle)` | 0.4 mm | 0.28 mm | `0.28mm Standard @Snapmaker U1 (0.4 nozzle)` | Same as above, fewer stray color blobs |

### Filament (`filament/`)

*(None yet — ready for future filament profiles.)*

### Machine (`machine/`)

| Profile | Inherits | Adds |
|---|---|---|
| `Snapmaker U1 (0.4 nozzle) Brush Wipe` | `Snapmaker U1 (0.4 nozzle)` | Wipes the nozzle on the U1's built-in brush after every tool change (no filament purged) |

---

## Why the Fast Multicolor Profiles Are ~2× Faster

Profiling multi-color prints sliced with Snapmaker Orca's default `0.24mm Standard @Snapmaker U1` preset showed that **over 50% of total print time and filament** went into the default oversized prime tower (`54 mm³` per toolchange with ribbed walls on every layer) and **~20%** into dense `35°` tree supports.

Because the **Snapmaker U1** is a 4-nozzle toolchanger with dedicated hotends, these profiles safely optimize multicolor printing without sacrificing structural integrity:

- **Prime tower disabled (`enable_prime_tower: 0`):** Colors never mix inside a nozzle, so no color purge is needed. The trade-off is ooze: `SM_PRINT_PREEXTRUDE_FILAMENT` purges and wipes each tool only the *first* time it is used in a print, so later changes can leave small blobs. The Clean variants below address this. Compact fallback tower settings (`16 mm` width, `8 mm³` volume, `wipe_tower_no_sparse_layers: 1`) are pre-configured if you ever choose to toggle the prime tower back on.
- **Slim tree supports (`tree(auto)`, `tree_slim`, build plate only):** Overhang threshold raised to `50°` with `support_filament: 0` (active toolhead on each layer, avoiding unnecessary toolchanges just for supports), `1` support wall, and `220 mm/s` support speed.
- **Light & strong internals:** `2` walls, `10% gyroid` infill with `infill_combination: 1` (infill every 2 layers), `3` top/bottom shells, and a `4 mm` outer brim for tall/narrow prints.
- **Fast, safe speeds & standby:** `200 mm/s` outer wall, `280 mm/s` inner wall, `300 mm/s` sparse infill, `12,000 mm/s²` default acceleration (`5,000 mm/s²` outer wall), and `ooze_prevention: 1` with `-40°C` standby (`180°C` for PLA — prevents oozing while reheating quickly).

### Benchmark (80 mm 4-Color Figurine with Tree Supports)

Measured directly in Snapmaker Orca (`Snapmaker U1 (0.4 nozzle)` + `Snapmaker PLA SnapSpeed`):

| Profile | Sliced Time | Filament Used | Speedup vs 0.24 Standard |
|---|---:|---:|---:|
| `0.20mm Standard` (default tree + prime tower) | 3h 39m | 61.3 g | — |
| `0.24mm Standard` (default tree + prime tower) | 3h 10m | 62.1 g | 1.00× |
| `0.24mm Fast Multicolor @Snapmaker U1 (0.4 nozzle)` | **1h 42m** | **22.6 g** | **1.86×** |
| `0.28mm Fast Multicolor @Snapmaker U1 (0.4 nozzle)` | **1h 28m** | **22.0 g** | **2.15×** |

---

## Clean Variants: Fewer Color Blobs, Still No Tower

After its first use, a tool goes from the dock straight to the part, unwiped. On a two-dog, 4-color test print sliced at 0.24 mm (365 tool changes; the model itself sets 3 walls and 15% infill), 175 changes started directly on a visible outer wall.

| Change | Where | Effect |
|---|---|---|
| `is_infill_first: 1` | Clean process profiles | Ooze lands in infill/gap fill where the region has any: outer-wall starts drop from 175 to 46 |
| `reduce_crossing_wall: 1` | Clean process profiles | Fewer travels dragging a nozzle across visible walls |
| `seam_position: back` | Clean process profiles | Seams go to the rear: on the test print, outer walls starting in the front third drop from 48% to 6%. **Place the model with its front facing the front of the bed** |
| `staggered_inner_seams`, `wipe_on_loops`, `wipe_before_external_loop` | Clean process profiles | Hide seam starts and ends inside the wall where there is an inner wall to hide them in |
| `small_perimeter_threshold: 4`, `small_perimeter_speed: 25%` | Clean process profiles | Wall loops shorter than about 25 mm (eyes, lines, small color patches) print at 50 mm/s instead of up to 200; costs under 1 min on the test print |
| `ROUGHLY_CLEAN_NOZZLE` after each change | `Brush Wipe` machine profile | Covers the remaining regions, which are too thin to have an interior |

- **Time:** the process changes add about 2 min to a 1h 15m print. The brush wipe adds roughly 2 s per change (estimated, about 11 min for 365 changes) and is **not** included in the slicer's time estimate.
- **Possible downside:** infill-first can show faintly through the 2 walls. If it does, use the original process profile with the `Brush Wipe` machine profile.
- **Why not Orca's "Flush into objects' infill"?** For the U1, Orca only runs it for single-extruder multi-material printers with a prime tower, so it has no effect here.
- **Check for object overrides:** settings saved on an object in a `.3mf` (layer height, walls, infill) beat the profile. Right-click the object to clear them if a print is slower than expected.
- Keep the brush and silicone wiper clean, or they will put color back on the nozzle.

---

## Mainline OrcaSlicer (one slicer for several printers)

`mainline/` holds the two Clean process profiles, the Brush Wipe machine profile and three filament profiles ported to mainline [OrcaSlicer](https://github.com/OrcaSlicer/OrcaSlicer) 2.5.x, whose built-in U1 presets have different names and formats. The files are not interchangeable with the Snapmaker Orca ones. Tested by slicing only.

Where mainline's built-in U1 presets differ from Snapmaker Orca's, these profiles use Snapmaker's values:

- **Brush Wipe (machine):** Snapmaker's start G-code (two nozzle cleaning passes, its cleaning temperatures, full 11x11 bed mesh), plus its October 2026 fix for "print by object": the lift before a tool change goes to an absolute height, while mainline 2.5.5 adds that height to the current one.
- **Generic PLA / PETG / TPU (Snapmaker values) (filament):** bed temperature, cooling, flow and retraction as in Snapmaker Orca. For the 0.4 nozzle. `Snapmaker PLA SnapSpeed` already matches in mainline, so it needs no copy.

Not carried over: the `Graphic Effect Plate`, which mainline does not know. Select the build plate that is really on the printer, because it sets the bed temperature.

```bash
./install.sh --mainline   # copies into ~/.config/OrcaSlicer/user/default/
```

---

## Installation

### Option 1: Install Script (Linux)

```bash
git clone https://github.com/ricardodeazambuja/SnapmakerU1-Profiles.git
cd SnapmakerU1-Profiles

# Copy profiles into ~/.config/Snapmaker_Orca/user/default/
./install.sh

# Or symlink them so 'git pull' automatically updates Snapmaker Orca:
./install.sh --symlink
```

### Option 2: Manual Install (Linux / macOS / Windows)

1. In Snapmaker Orca, open **Help → Show Configuration Folder**.
2. Open `user/default/` (or your logged-in user ID folder under `user/`).
3. Copy the `.json` and `.info` files from `process/`, `filament/`, and `machine/` into the matching subfolders.
4. **Restart Snapmaker Orca**. The profiles will appear under **User presets** whenever `Snapmaker U1 (0.4 nozzle)` is selected.

## Contributing / Adding More Profiles

Save your preset in Snapmaker Orca, copy its `.json` and `.info` pair from `user/default/{process,filament,machine}/` into the matching folder in this repo, update the table in `README.md`, and commit.
