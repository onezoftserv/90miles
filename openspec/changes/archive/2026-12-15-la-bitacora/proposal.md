# Proposal: la-bitacora

## Why

The Recuerdos page showed totals (travesías, llegadas, the farthest island) but no single run. A player who just lost on island 3 could not see that the run before reached island 4. A short log of the last runs makes progress readable at a glance, and it gives the Experiencia level a story: "this is why the sea goes easier on you now". This is the last part of piece 5 (`la-memoria`) in `la-experiencia/design.md`: `los-recuerdos` built the page, this adds the run log and the album count.

## What Changes

- **The profile keeps the last 8 runs**, newest first, in `user://perfil.cfg` (section `bitacora`): run number, islands reached, days, landed or not, and how it ended (the summary's cause label, in the local player's language).
- **The record line adds the creature album count** ("Álbum: 5 de 11") once a kind has been seen.
- **The Recuerdos page shows the last 4** under "Bitácora": "14 · Llegaste en 4 días" or "13 · Isla 4, día 3 · Se ahogó".
- **Closed keepsakes are dimmed** instead of marked "(cerrado)": with three columns the mark pushed the page past its panel. Boost and keepsake buttons clip rather than grow.
- A manual capture scene, `tests/manual/capture_recuerdos.tscn`, renders the title and the Recuerdos page to PNG under xvfb.

## Impact

- `perfil.gd` (new section, bounded on load), `recuerdos_keeper.gd` (logs at close), `recuerdos_screen.gd/.tscn`.
- Local only: each install logs its own runs; nothing is synced. Solo and co-op log the same way.
