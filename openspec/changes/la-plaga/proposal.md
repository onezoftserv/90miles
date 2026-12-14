# Proposal: la-plaga

## Why

`docs/BESTIARY.md` has the mosquito cloud ("The mangroves at dusk. There are no words.") and sand fleas (the added rows); `TASKS.md` lists both as unbuilt, and the `GAS_CLOUD` behavior has no brain. Dusk has no cost of its own today: it is the wait before a night launch. A pest that makes the party choose where to wait (away from the brush, by a fire, in the water) gives that wait a decision.

## What changes

- A `GasCloud` brain (`scripts/ai/gas_cloud.gd`): it never moves or strikes; a player standing inside its `area_radius_tiles` gets its METER_ADD `aura_effects` as that much a second. A player in the water is out of it; with a SMOKE counter, so is a player a lit fire's light covers. HOVER or BITE.
- **Mosquitoes** (`mosquitos`): at dusk over the brush (SCRUB) on the sandbar, coast cay and reefs, 1–2 clouds, radius 3 tiles: −0.5 energy and −0.5 Ánimo a second. Gone when night falls.
- **Jejenes** (`jejenes`, the Cuban sand flies the bestiary calls sand fleas): at dusk on the beach, 60% of islands, radius 2.5 tiles: −0.3 Ánimo a second. Gone at night.
- Both are fire-shy (a FIRE_LIGHT → DISPERSE counter: lighting a fire thins them like the crabs), have no health (nothing to swing at), and get album notes in both languages and own pixel art.

## Capabilities

### Modified
- `creatures-ai`: "Clouds of biting things at dusk".

## Impact

New `gas_cloud.gd`, two creature files and sheets, `creature_art.tres`, `apuntes.tres`, `test_la_plaga_solo.gd` (1 player offline).
