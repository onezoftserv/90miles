## Why

Read in a run alone (seed 707, 2026-12-23): the player's own body speaks for several people. "Mientras más esperemos, peor" when the norte starts, "Si nos vamos es ahora" when a squall keeps the patrol boat in port, and at the hotel "aguanta otro con nosotros adentro". The libreta does it too: whoever brings down El Tigre by themselves reads "Matamos al Tigre". Alone there is no "nosotros", and the feat is theirs.

## What Changes

- The player's own lines ashore, their feats in the libreta, and what a set piece says of what they did, speak for one: the norte's first line, the squall's for a raft that is ready, the hotel's, the bat's, the drowned man's, the hammerhead's and nine of the feats.
- They read as well with friends beside, so there is one wording and not two.
- What is said aboard stays: "¡Nos vamos pa'l este!" is the player and the raft.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: a new requirement beside "Una persona es una persona", "The player speaks for one".
- `ui-shell`: "Telling the half-built hotel", its line.

## Impact

- `game/resources/`: `feat_lines.tres`, `al_bate_tuning.tres`, `norte_tuning.tres`, `weather/squall.tres`, `chains/storm_family.tres`, `creatures/cornuda.tres`, `set_pieces/el_ahogado.tres`, `dialogue/voz_propia.tres`; `docs/ISLANDS.md`.
- Tests: `test_habla_por_uno_solo.gd` (one player, offline), and the three that quote the hotel's line.
