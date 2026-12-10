# Proposal: bengala

## Why

Once the patrol has an interest, the player's only tools are to hide or to run: nothing lets them decide where the squad looks. The study's "Bengala" (engagement review; items row "A thrown flare sends the patrol to search where it lands") asks for one consumable that buys time by pointing the patrol somewhere else. The flare existed only in the docs.

## What Changes

- **The flare** (`flare`): a one-use item, found in buried caches. "Tirar" throws it 7 tiles the way the player faces; the host works out where it lands (the farthest dry point along that line; at the feet when there is none; lost if thrown from the water into the water) and it burns there 40 s as a red light.
- **The patrol looks at it.** A patrol boat in sight within 18 tiles of a burning flare goes for it, once per flare: on its lap or searching, that is an alert on the flare (the squad lands when it can and walks to the flare first); locked on a player, the lock breaks for the flare; with its squad already ashore, the squad's last known position moves to the flare and the light turns to it. A chase at sea is not broken.
- **And at nobody else, for a time.** While a flare that boat went for still burns, the boat spots nobody: the beam and a lamp's light fill the meter as always, but the spot is dropped. When the flare dies the boat sees again. Soldiers ashore keep their eyes: a soldier who walks into a player still spots them.
- **It is a light.** A burning flare clears the dark for 4 tiles, holds the raid's crabs at 3, and shows a player standing in it like a lamp does.
- A squall burns it out three times as fast; fog hides it from the boat; at most 4 burn at once.

## Solo

One offline player throws it alone, and for a lone player it is the only way to be in two places: the flare on the east beach, the raft on the west. Tested with exactly 1 player, offline (`test_bengala.gd`), plus host and client (`test_lights_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Throw, burn | 7 tiles, 40 s | `items/flare.tres` (its DECOY effect) |
| Light: pool, crabs, seen | 4, 3, 14 tiles | `flare_tuning.tres` |
| Squall | burns × 3 | `flare_tuning.tres` |
| At once | 4 | `flare_tuning.tres` |
| The boat sees it from | 18 tiles | `creatures/patrol_boat.tres` `decoy_sight_tiles` |

## Calls made without the owner (review after playing)

1. **A flare on a quiet lap calls the patrol in.** It is an alert like smoke: the squad lands. The flare chooses where they search; it does not make them leave. Thrown with no boat in sight it only burns.
2. **Facing is the host's.** The simulation has no facing, so the host keeps the direction each body last moved in (down before it ever moved). The client sends nothing but the use.
3. **The throw flies over water** and lands on the last dry point of its line; there is no arc, no bounce and no aiming reticle.
4. **Only the boat is blinded**, not the soldiers, so a flare is no licence to walk through the squad.
5. **Found only in buried caches** for now (see `la-chismosa` call 5).
6. **No sound**; the icon is own work, rough.
