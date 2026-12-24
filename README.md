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

### Filament (`filament/`)

*(None yet — ready for future filament profiles.)*

### Machine (`machine/`)

*(None yet — ready for future machine profiles.)*

---

## Why the Fast Multicolor Profiles Are ~2× Faster

Profiling multi-color prints sliced with Snapmaker Orca's default `0.24mm Standard @Snapmaker U1` preset showed that **over 50% of total print time and filament** went into the default oversized prime tower (`54 mm³` per toolchange with ribbed walls on every layer) and **~20%** into dense `35°` tree supports.

Because the **Snapmaker U1** is a 4-nozzle toolchanger with dedicated hotends and docked pre-extrusion / silicone nozzle wiping (`SM_PRINT_PREEXTRUDE_FILAMENT`), these profiles safely optimize multicolor printing without sacrificing structural integrity:

- **Prime tower disabled (`enable_prime_tower: 0`):** Relies on the U1's docked pre-extrusion wipe + `inner wall/outer wall/infill` wall order so any tiny startup pressure variation is absorbed inside the hidden inner wall before printing the outer surface. Compact fallback tower settings (`16 mm` width, `8 mm³` volume, `wipe_tower_no_sparse_layers: 1`) are pre-configured if you ever choose to toggle the prime tower back on.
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
