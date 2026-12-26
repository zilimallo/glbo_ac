# `z1_bss` Modular Source Layout

Source files under `src/` are assembled into the single Roblox-loadable bundle `../main_testing.lua` via `build.ps1`.

## Build Command

```powershell
powershell -ExecutionPolicy Bypass -File "D:\z1_glbo_al\z1_bss\build.ps1"
```

`build.ps1`:
- Expands all `-- @include <path>` directives in `src/base_testing.lua` (supports nested includes).
- Verifies UTF-8 (no BOM), 100% CRLF, and tab-only indentation across every module and the final bundle.
- Runs `luau-compile --binary` automatically against `main_testing.lua`.

## Current Modules (Phase 1)

| Module | Responsibility |
| :--- | :--- |
| `src/base_testing.lua` | Core script shell with `-- @include` directives (gradually shrinking per phase) |
| `src/beesmas26/tracker.lua` | `state.beesmas26`: Hidden Treasures, Live Runes, Multi-Anomaly tracker, Snapshot & Recorder, Lob FX exact tracker |
| `src/beesmas26/runner.lua` | Auto Activate Rune (remote `LocalRunes` check), Auto Rose Bramble, Auto Sunflower Beams, Auto Bamboo Minigame |
| `src/beesmas26/ui.lua` | `Toys -> Treasures & Runes` controls and `Recorded Anomaly Logs` viewer |
| `src/movement/glider_nav.lua` | `state.gliderNav`: A\* Glider links, `SteeringVelocity` detection, Direct Glide, Cannon Glide, Glider Hop |
| `src/farming/lobs.lua` | `pickLob` and `collectLob` field-level lob collector |

## Next Planned Extractions

- **Phase 2:** `src/hud/activity_hud.lua`, `src/farming/tokens.lua`
- **Phase 3:** `src/movement/pathfinding.lua`, `src/progression/auto_prog.lua`
