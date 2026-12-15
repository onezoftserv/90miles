# Proposal: los-rayos

## Why

`docs/BESTIARY.md` lists lightning (*rayos*) among the weather events still to build: it strikes the tallest point, and the counter is to stay low. `TASKS.md` gives it to the storm key ("lightning goes with the storm key"), whose hurricane is the island's boss. Today that storm only pushes and wears down whoever is out in it, so it is felt but never seen to strike. `WeatherData` already has a HAZARD kind, a DURING_STATE trigger, a STRIKE_TALLEST hazard and fields for its damage and interval. Nothing reads them yet.

## What Changes

- **Lightning as data.** A new weather `rayos` (`game/resources/weather/rayos.tres`): kind HAZARD, trigger DURING_STATE, comes with the storm key's storms (`requires_weather_ids` the hurricane and the squall, `chain_families` STORM), hazard STRIKE_TALLEST, 20 damage, a strike every 12 s, each strike marked 1.5 s before it falls (tell WARNING_MARKER). The numbers the weather does not hold go in `lightning_tuning.tres`: how early the strikes start, the spread of the interval, the reaches and the lines. It is the first reader of these weather fields.
- **The strikes.** A keeper (`LightningKeeper`, the same path on every peer, like the hurricane's) runs on any island whose chain family a lightning weather lists. From 30 s before such a storm comes in until it passes, the host strikes on its own seeded dice. Each strike picks one exposed player: on the island, on their feet, under no roof and in no dry pit. It aims at the tallest thing near them. A standing POI that draws lightning (the casuarina grove) within 3 tiles takes the bolt; otherwise the bolt falls where the player stands. The spot is marked on the ground on every peer 1.5 s before the bolt falls. When it falls, everyone standing within a tile of it loses 20 health, with the cause `lightning` ("el rayo"). A crouched player is never struck ("stay low"), and neither is a sheltered one. When nobody is out, the bolt falls on the grove or on open ground far from everyone, for the show.
- **Seen and heard.** Every peer draws the mark, the bolt and a flash of the screen (no full-screen white with "Reducir destellos"), and hears the thunder crack. The first bolt that falls near a player on an island makes them say a line that teaches the counter.
- **A death of its own.** The cause `lightning` gets its label and its own death lines.
- **The run bot** crouches when a strike is marked within its reach (every policy but the novice). The storm key's bands are measured with lightning against without it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `weather-daynight`: lightning on the storm key (when it strikes, whom, where, the mark, the shelter and the crouch, solo and joiners).
- `survival-meters`: the lightning's harm and its cause id.
- `art-pass`: lightning on screen (the mark, the bolt, the flash, the thunder; "Reducir destellos").

## Impact

- New: `scripts/world/lightning_keeper.gd`, `scripts/world/lightning_tuning.gd` + `resources/lightning_tuning.tres`, `resources/weather/rayos.tres`, a drawing node for the strike, tests `test_los_rayos.gd`, `test_los_rayos_solo.gd`, `test_los_rayos_net.gd`.
- Changed: `PoiData` (a flag for a POI that draws lightning; `pois/casuarinas.tres` sets it), `DeathCause` (`lightning`), `death_one_liners.tres` (its lines), `sandbar_island.gd` (furnishes the keeper), the run HUD (the near-strike line), `tests/helpers/run_bot.gd` and the bot table (the crouch; a switch to measure without lightning), `docs/BESTIARY.md`, `docs/ISLANDS.md`, `TASKS.md`.
- The storm key gets harder only for players who are out in its storms, so its run-bot bands are measured again. No other island changes: lightning lists only the storm family, and widening it later is a data edit.
- Networking: two host RPCs on the keeper (a strike marked, a strike fallen) and the meters' existing sync. Nothing for a joiner: a strike is over in 1.5 s.
