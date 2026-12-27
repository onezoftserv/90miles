## Why

Seen in a drawn run on the hotel's key (seed 707, 2026-12-23): a fog bank lay on the island for the hurricane's whole warning, so the weather window read "Neblina" and never "Ciclón 2:19". The window holds one thing and the current weather's name came first. A squall on the last bar does the same to the tide's six minutes. These two clocks are the ones a player plans the whole stay by, and fog and rain can be seen without a sign.

## What Changes

- The weather window shows first what is running out: the hurricane's countdown while it is warned, or the time the last bar still has.
- With nothing left to count it reads as before: the weather's name, the squall felt coming, the norte, the wind that fills a sail.
- No clock, weather or number changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: a new requirement beside "Telling the hurricane" and "Telling the last tide", "A countdown is never covered".

## Impact

- `game/scenes/ui/run_hud.gd` (`refresh_weather`), `game/scenes/ui/flood_watch.gd` (`is_counting`).
- Tests: `test_la_cuenta_no_se_tapa_solo.gd` (one player, offline).
