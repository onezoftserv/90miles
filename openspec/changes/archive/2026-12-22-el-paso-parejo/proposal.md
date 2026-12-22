# Proposal

## Why

Measured on 2026-12-21 (main 5dfaa39, `perf_probe`, headless, one container): a frame on the biggest reef spends about 7 ms in scripts, and a quarter of it is the HUD finding its own windows. `RunHud.panel_rects` walks every node under the HUD (0.28 ms) and the raft arrow, the teammate pointers, the patrol band, the rest line and the prompt each ask for it every frame, most of them with nothing to place. On a slow laptop that is the difference between a steady 60 frames a second and not.

## What Changes

No rule, number, message or picture changes.

- The HUD keeps the list of its windows and walks its tree again only after a window came or went.
- The patrol band asks for the windows only when it has a boat to place, and draws again only when it has or had one.
- `tests/manual/perf_probe.tscn` measures frame time and each script's share, island by island, so the next slow piece is found by measuring.

## Capabilities

### Modified Capabilities

- `build-verification`: a frame-time probe.

## Impact

`scenes/ui/run_hud.gd`, `scenes/ui/patrol_horizon.gd`, `scenes/ui/rest_overlay.gd`, `tests/manual/perf_probe.*`; tests in `test_el_paso_parejo.gd`. Solo: a lone offline player's HUD is the one measured and tested.
