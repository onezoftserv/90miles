## Why

Playing the last island as a newcomer (2026-12-22), midday heat went from 0 to sunstroke in about a minute of work on the raft, and the character kept saying to get into the shade. The last bar has no shade: only the water cools there, and nothing says so. The tide notice of that same bar ("Se fue el banco") also stayed on screen for the whole last crossing, after the bar was behind.

## What Changes

- On an island where no cell gives shade, the character's heat, burn and sunstroke lines name the water instead of a roof.
- The weather window stops telling the last tide to a player who has left the bar.

## Capabilities

### Modified Capabilities

- `ui-shell`: the spoken heat lines follow what the island has; the last tide's window ends with the bar.

## Impact

`meter_voices.tres`, `meter_voices.gd`, `run_hud.gd`, `TerrainQuery.has_shade`. No number changes and nothing new is sent.
