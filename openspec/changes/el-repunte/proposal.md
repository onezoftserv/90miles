# el-repunte

## Why

The tide turns twice a day on every island (mareas), the king tide floods the sandbar (la-marea-viva), the last tide climbs the final bar in steps (las-noventa-millas) and the hurricane's surge rides over the storm key (el-ciclon), all in silence. TASKS.md still lists "sounds for the tides" as open from wave 3, and el-griterio (PR 254) left them to their own work. PR 247 built the king tide and added no sound; no open PR adds one.

## What changes

- **3 generated one-shots** in `tools/audio/sounds.json`, rendered by `tools/audio/sfx.py` (own work, like the other generated sounds): `tide_flood` (water creeping up the sand in slow laps), `tide_ebb` (a hiss draining off the sand, with a few gurgles and drips) and `tide_surge` (a heavy rush of the sea over the land). Listed in `sound_bank.tres`, `mix.json` (the turns as cues, the surge in the alarm tier, like the swell), `assets/audio/sfx/License.txt` and `assets/CREDITS.md`.
- **`WorldSounds` reads the island's tide** (`TideKeeper.of` the session, which every peer runs from the same clock) and plays:
  - the tide coming in or going out as it turns, from the tidal ground nearest this peer's player (the band, the cave's chamber, the mangrove's rim, the tide pools), so a player far inland, or on an island with none, hears nothing;
  - the existing `big_splash`, if this peer's player stands in the cave's chamber as it floods;
  - the king tide coming in as a surge from its nearest flooded cell, and going out as an ebb;
  - each step of the last tide on the final bar as a surge, the last one 3 dB louder;
  - each rise of the hurricane's surge as a surge, and an ebb once it has gone.
- Ids and the last step's lift are in `CreatureSoundTuning` ("Tide" group).

Client-side sound only: no synced property, RPC, autoload or simulation change. No player-facing text.

## Solo

Every cue reads only what one peer already holds, so one offline player hears all of them. `test_el_repunte_solo.gd` runs them from the shell with exactly 1 player, offline, on the island's own tide.

## Calls made

1. **Generated sounds, not recordings**, for the same reason as la-bulla and el-griterio: own work, reproducible, and they swap for recordings later.
2. **One surge sound for every sea that rises over the land** (king tide, last tide, hurricane surge): they mean the same thing to the player, so they sound the same.
3. **The day's turn is placed, the big floods are not.** The turn happens on a strip of beach, so it comes from the nearest of it; the last tide and the hurricane's surge are the sea all round.
4. **No sound for the tide's warning creep or the chamber's cache.** The warning is drawn on the band already, and searching the cache has its own work sound.
5. **A player who joins mid-run may hear one surge as they arrive**, when the last tide's step they are sent lands after the reader's first look (as el-griterio's call 5). It is one sound, so it is left.
