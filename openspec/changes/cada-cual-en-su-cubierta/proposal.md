# cada-cual-en-su-cubierta: the ship's animals each in their place

## Why

Playing the shipwreck reef as one whole island (2026-12-22), alone, on nine seeds, three of its creatures did not do what their design says:

- **The rats** are meant to nip "whoever crowds them". In a ship whose passage is two cells wide it is they who end up at your heels: 6 to 12 nips (18 to 36 health) on nearly every visit, close to all the bites they have.
- **The night's land crabs** go for the nearest food on the ground, however far, and the galley's cans are the island's only food left lying. Every crab of the shore walked into the ship, 7 to 9 of them in her one way out: 40 to 60 health gone in a few seconds on two seeds of eight, in a corridor with nowhere to step aside.
- **El Tigre** is called by every dive that counts, and swims 2.5 tiles a second. From where she roams (40 to 80 tiles) she got to the engine room when three dives in a row were long over: she was met on one seed of nine. The warning painted on the bulkhead was not true.

## What Changes

- A rat keeps three tiles off a player while it has somewhere to go, and leaves the food at his feet until he is gone. Walk up to one and stay, and it still bites.
- A land crab never steps on a ship's plates, sound or rotten: it goes for no food aboard and gives up whoever climbs up. The camp in the bow is reef, not plate, and stays theirs.
- El Tigre comes to a call at twice her speed until she is there or has somebody to circle. Her circle, her tell and her strike are as they were.

## Capabilities

### New Requirements

- `creatures-ai`: "A wary thief", "Ground a thief shuns", "A called hunter hurries".

## Impact

- `game/scripts/data/creature_data.gd` (`wary_tiles`, `shunned_terrain`, `called_speed_mult`), `game/scripts/ai/night_thief.gd`, `game/scripts/ai/creature_nav.gd` (`land_without`), `game/scripts/ai/patrol_circle_strike.gd`; `rata.tres`, `land_crab.tres`, `el_tigre.tres`.
- No other island changes: the plates are the freighter's alone, the rats live aboard, and only her engine room calls a hunter.
- Everything runs on the host as before; no new message.
