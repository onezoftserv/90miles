## Why

Twelve runs in a row on one profile (`docs/reviews/2026-12-22-play-again-review.md`, findings 7 and 8) showed that nobody remembers you: Ramón introduces himself on the tenth run in the same five lines as on the first, although `docs/GAME_DESIGN.md` promises "¿Tú otra vez?". The libreta draws each island's line afresh from four, so a second run often reads the page the first one wrote.

## What Changes

- The profile counts, for each person who remembers, the finished runs in which this player met them.
- Ramón, Caridad, Fefa, Mirta, Tito, El Loco and Rosita greet a known face with lines of their own, and all but Rosita have others from the fourth run on. Rodríguez opens the acta so for a party with somebody he caught in another run.
- In co-op each player is greeted by their own past.
- The libreta reads a line of a pool again only once the pool's others have been read, and then the one read longest ago.

## Capabilities

### Modified Capabilities

- `endings-progression`: NPC memory.
- `libreta`: a line per island, and the memory of what was read.

## Impact

`Conocidos` (new), `Perfil`, `RecuerdosKeeper`, `CoopSession.ask_carried`, `PlayerBody.known_by`, `ConditionCheck` (the RETURNING kind, reserved until now), `NpcData.remembers_across_runs` (reserved until now), `Libreta`, eight dialogue files. Words only: no price, favour, trust or rule changes, so no balance measure is needed.
