# Design: la-jauria

## Context

See proposal.md for why. What the pack builds on:

- **Brains.** `NightThief` (the land crab) keeps out of a fire's light, takes food from the ground, pinches at most `thief_bites` times and gives a chase up. `NightRaid` marches on carried food and stops at the light, the water and the raft. `PackSwarm` is the barracuda school: water only, darts at shiny things, breaks after 3 deaths. `StrayFollow` and `Feeding` (an ITEM_FED counter; a hand-over is `CreatureBrain.fed`). The base `CreatureBrain` has the leash, the give-up tell (GIVE_UP, home, rest), the pack call (`begin_chase` / `join_chase`) and the windup.
- **The world.** `CreatureWorld.is_sheltered` is the raid's counters in one call: water, swimming, a beached raft's ring, a fire's light, a holding lamp. It also has `prey()` (no captive or taken player), `food_pickups()`, `take_from_pickup`, `pack_of`, `record.kill_count` and `weather()`.
- **Sync.** Position, facing, state, windup, voice and hit serials already reach every peer. Meters and inventories are host-owned and synced.
- **The clock.** A 720 s day: dawn 0–60, day 60–360, dusk 360–420, night 420–720. It runs on through islands and crossings. Storm key stays in the bot runs are 430–770 s, so most stays see some of a night.
- **The hurricane** is weather `huracan`, warned at the landing and blowing 150 s later for 240 s.
- **The Músico's songs** (`Sabor`): son, guaguancó and bolero, 45–60 s each, heard within 8 tiles of him.
- **The resort.** `planta_electrica` stands 6–30 s from the landing and at least 10 tiles from the hotel, with 2–4 drums and 1–2 fuel jugs within 2 tiles of it. The almendrón route needs the drums.
- **No drop action.** Players have no way to put an item down. Food lies on the ground from loot, a full bag's overflow, a nasa's bait and kills.

## Goals / Non-Goals

**Goals:**
- The pack is data on one new machine.
- It is a real night danger, with tells a player can read and several counters that work solo.
- The shed's drums cost something to take by day.
- Everything runs on the host, with nothing new to sync.

**Non-goals:**
- Dogs on the family's key, and taming or befriending a feral dog.
- Dogs that swim, or that go for companions or other creatures.
- Scaling the pack with the party.
- New sounds.
- The botija and the apagón set piece.

## Decisions

### D1. A new machine, PACK_HUNT

The bestiary sketched the dogs as "`pack_swarm` on land". `PackSwarm` is the water school: it can only stand in water, aims at shiny things and takes shiny decoys. The dogs need a den, the clock, a hunt with one dart at a time, meat, light and a song. Putting both in one script would make two machines in one file, so the dogs get `PackHunt` (`scripts/ai/pack_hunt.gd`), and `PACK_HUNT` is appended to `CreatureData.Behavior`. Its numbers are the file's. The constants are only its shape: the dart burst 1.6, the dart's 1.5 s limit, the eaters' 1.5-tile ring and the prowl's wander step.

The states are DEN, GROWL, PROWL, STALK, SET, DART, BACK, FETCH, FEAST, CALM, COWED, LIGHT_FLEE, GIVE_UP and HOME. The names are the drawn animations' (`CreatureAnim.pick`) and the libreta's.

### D2. Six new fields, and the old ones reused

A "Pack hunt" group in `CreatureData`. Each new field defaults to 0 or empty, so no other creature changes:
- `den_warn_tiles` (5): the growl radius.
- `den_guard_tiles` (2.5): the radius at which the den is pressed.
- `prowl_tiles` (16): how far from its den it roams at night.
- `circle_tiles` (3.5): how far out it circles its quarry.
- `bite_cap` (3): bites between two dawns.
- `den_weather_ids` (`huracan`): weathers it waits out at the den. These ids are weather references.

The rest are existing fields:
- `lair_leave_phases` [NIGHT]: when it hunts.
- `sight_radius_tiles` 8.
- `pack_call_tiles` 12 and `pack_call_max` 4.
- `circle_time_s` (2, 3.5): the pack's pause between darts.
- `windup_s` 0.6: the crouch.
- `attack_cooldown_s` 1.5: backing off after a bite.
- `attack_range_tiles` 0.8.
- `retreat_time_s` 4: backing off after a blow.
- `leash_tiles` 20, `give_up_s` 1 and `give_up_rest_s` 30.
- `flee_after_group_deaths` 2.
- `steal_from` [GROUND] and `steal_item_tags` [MEAT].
- `scare_radius_tiles` 6: wildlife scatters from it, and a fed stray barks at it.

Its ITEM_FED counter (the MEAT tag, DECOY, 45 s, 1.5 tiles) gives the meal's length and the hand-over reach. Its SONG counter (CALM, 30 s) gives the calm after a song.

### D3. The den and the clock

The den is the creature's nest: its post cell. In the phases of `lair_leave_phases` (NIGHT) and while no den weather blows, it prowls. At any other time it keeps to the den (DEN / GROWL). At dawn every dog's bite count goes back to 0 and every hunt ends: the hunters go home.

By day a pressed den (a player within 2.5 tiles) starts a hunt of that player with the pack call. The hunt ends when the player is more than `den_warn_tiles` from the den: that dog's den for a dog that was called. The hunters then walk home without the give-up tell, because they did not give up: they won.

### D4. One dart at a time, with a pause for the whole pack

A hunter may crouch only when two things hold. Its own stalk timer has run, and no dog of its kind within `pack_call_tiles` is crouching or darting. When a dart ends, by a bite or a miss, the dog restarts the stalk timer of every hunter of its kind within that radius from `circle_time_s`. The host advances creatures one after another, so a dog that turns to SET is already SET when the next one looks, and two never set in the same tick.

At 2–3.5 s of pause, 0.6 s of crouch and about 0.5 s of dart, the pack bites once every 3–4.5 s: about 1.5 health a second against a player who stands still. Without the pack-wide pause, four dogs would bite every 1.3 s.

### D5. The dart

A dart runs at 1.6 times the dog's speed (8 tiles a second), for at most 1.5 s, and bites within 0.8 tiles. The 0.6 s crouch is the quarry's warning: a walker (4 tiles a second) going straight away from a dog on the ring (3.5 tiles) is 5.9 tiles off when it springs and is caught in about 1.3 s, while a runner (6) is 7.1 tiles off and would take over 3 s, past the limit. So a walker is bitten and a runner is not, and running away costs energy. A missed dart backs off like a bite. (The first draft had 1.2 s, which a walker going straight away outran.)

### D6. A bite cap

Each dog lands at most `bite_cap` (3) bites between two dawns, then lies at its den until dawn. This is the land crab's rule (`tuning-pass-1`, `thief_bites`): five dogs can take at most 90 health in a night, so the pack alone cannot kill a healthy player who stands still. The hurricane, the lightning and the pool are the resort's other dangers. The bands decide whether 3 holds; the cap, the pause and the post count are all data.

### D7. Shelter is the raid's rule

The quarry is sheltered by `CreatureWorld.is_sheltered`, so players learn one rule for crabs and dogs. A dog stands only on dry land (the `dry` grid, as the stray does). It never steps into, or deeper into, a fire's light or a holding lamp's radius, as `NightThief` and `RaidLights.blocks` do. It never comes within the raft-safe distance of a beached raft. Lit round, it runs out of the light (LIGHT_FLEE).

A hunted player who reaches shelter is given up the base way: GIVE_UP for `give_up_s`, home, then a rest of `give_up_rest_s`. A downed, captive or taken player drops out of the hunt, and so does a solo player in their last stand: bitten there, they could never save themselves.

### D8. Whom the pack hunts

A prowling dog looks over `prey()`: players not downed and within its sight, the light and the water ruling out the sheltered. Of these it takes the player with the fewest other players within `alone_radius_tiles` (5), then the nearest. That is the straggler in co-op and the lone player in solo.

The finder calls its pack with the base `begin_chase(..., provoked = true)`, and called dogs do not call again. Each hunter's spot on the circle is its rank among the hunters of that quarry (by instance id) times a full turn over their number. That spreads them round the quarry and keeps them clear of each other.

### D9. Meat

Meat is the MEAT tag: fish, crab, hutía, iguana, conch, lobster, oysters and the stews.
- **A dart into a hand.** A dart that reaches a quarry with meat in hand (`ToolVerbs.held_item`) takes one unit instead of biting.
- **A hand-over.** A press with meat in hand within 1.5 tiles hands one over (`Feeding.feed`, `fed` on the brain).
- **On the ground.** A prowling dog goes for meat lying within its sight, and a dog at its den by day for meat within `den_warn_tiles` of the den. Neither goes for meat in a light or in water.

The eater holds the meat (`carried`, which falls if it dies) and lies there (FEAST) for the counter's 45 s, then the meat is gone. Uncowed hunters and prowlers of its kind within `pack_call_tiles` walk over and lie within 1.5 tiles of it until the same moment. A meal is no bite and does not touch the cap.

Every piece of meat buys the whole pack's 45 s, so a 300 s night costs about 6 pieces. That is the trade the bestiary's "steal meat" asks for.

### D10. The song: a generic SONG trigger

`SONG` is appended to `CreatureCounterData.Trigger`. `CreatureWorld.singer_near(position)` returns a living player whose `Sabor` plays a song with `position` within that song's radius, or null. A dog with a SONG counter that hears one lies down facing the singer (CALM). It stays calm while it hears it and for the counter's `duration_s` after it last did, then goes back to its den, where it takes up the phase's behaviour again.

The trigger is in data, so the smugglers or a future creature can be calmed the same way. `CreatureWorld` already names `CoopSession`, and `CoopSession` names `Sabor`, so the new name adds no new load edge. The import checks it.

### D11. Blows

A blow it survives (`on_struck`) sends it back from the striker for `retreat_time_s` (BACK), and cancels a crouch or a dart. Its pack turns on the striker with the pack call unless the striker is sheltered.

The tell gives a player who watches the crouch a free hit. This is DST's pause around a hound's bite, and the reef shark's "hit it in its tell" rule (`el-hocico`). A struck COWED dog backs off and still never bites.

### D12. A broken pack

As with `PackSwarm.broken`: once `flee_after_group_deaths` (2) of its kind have died on the island since it came (`record.kill_count`), every dog goes to its den, COWED, for the stay. It growls at a player within `den_warn_tiles`, never hunts, bites or fetches, and still takes handed meat. The first dog to see it tells the feat `break_perro_jibaro`, which every libreta writes once a run (`feat_lines.tres`). The shed's drums are then free.

### D13. Posts, last in the table

One row: `perro_jibaro`, chance 1, `first_island_index` 1, terrain SCRUB, DUNE and BEACH, `min_landing_tiles` 6, `clear_tiles` 1, chains [`storm_family`], count 3–5, `near_poi_id` `planta_electrica`, `near_tiles` 4. It is appended after the iguanas, so every other row's dice stay where they were (la-piedra). Only the resort has the shed, so `near_poi_id` keeps the pack there.

The bestiary's "the family on the key feeds them" is read as: the family's key has no pack. The stray dog the posts sometimes stand there is all it has.

### D14. No party scaling

The posts table scales nothing. A pack is 3–5 dogs whatever the party. More players mean more fists, and the pack goes for the straggler (D8), so co-op's counter is to stay together. A solo player has the light, the water, the raft, meat, running, the crouch and, as a Músico, the song.

### D15. Art

The sheet is 13 cells of 24×16 on the stray dog's layout:
- `idle` ×3.
- `move` ×4.
- `growl` ×2: the bark frames with the head low and the teeth bared.
- `set` ×2: the forequarters low and the haunches up.
- `den` ×2: the sleep frames with the head raised.

The coat is a dark brindle from the master palette: `#8f563b` body, `#663931` shade, a `#b57251` chest and legs, and a few `#323c39` patches. The eye pixel is `#fbf236`, for eyeshine in the dark.

The hand source `tools/art/fixes/creatures/perro_jibaro.png` is made once from `stray_dog.png` by a throwaway recolour script and then fixed by hand. It is built through `tools/art/creatures.py` with a temporary recipe of the new sheet only, and the row is appended to `creature_sheets.json`. `perro_jibaro_frames.tres` adds `feast`, `calm` and `cowed` animations on the `den` cells.

### D16. Album, codex and note

The sight line is under 70 characters with no swear words (the album tests): whose dogs they were. The note's aware states are GROWL, STALK, SET, DART and BACK. Its perk is AWARE_MARK on SET: "Marca al perro que se agacha pa' tirarse." It is the edge a player who studied the pack gets.

### D17. Run bot

All but the novice:
- **The den.** Once the island is set up, the cells within `den_guard_tiles` + 1 of each dog's den go off the walking grids while the pack is unbroken. An attentive player walks round a den of dogs. The bot needs nothing at the shed: its route is the raft.
- **The hunt.** While a dog hunts an agent (that body is its chase target, in STALK, SET, DART or BACK), the agent waits in the shallows as for a raid (`_start_shallows`). The task ends when no dog hunts it.
- **The count.** A `RUNBOT dogs` line counts hunts, bites, meals and the bot's waits.

The table's `--posts-off=perro_jibaro` (la-iguana) measures the resort with and without the pack on the same seeds.

### D18. Sounds

None: sounds belong to the Duet chat (`el-griterio` has barks for the stray and the fisherman's dog). A hit falls back to `CreatureSoundTuning.default_hurt_id`. `state_sound_ids` can name a growl and a bite once those exist.

## References

- **Shattered Pixel Dungeon**
  - `actors/mobs/Mob.java`, the `AiState` classes `Sleeping`, `Wandering`, `Hunting` and `Fleeing`. **Borrowed:** the state set (DEN, PROWL, STALK/SET/DART and BACK/GIVE_UP). **Rejected:** waking by noise and stealth rolls; ours wakes by the clock and the den radius.
  - `actors/mobs/Thief.java`, `steal` and its `Fleeing` that keeps the item. **Borrowed:** what a thief holds falls where it dies. **Rejected:** running off with it. Ours eats where it took it, so meat holds the pack in one place.
- **Brogue CE**
  - `src/variants/GlobalsBrogue.c`, the horde catalog's jackal rows: a jackal leader with 1–3 jackal followers.
  - `src/brogue/Rogue.h`, `MA_AVOID_CORRIDORS` (hunting jackals keep to open ground), `MONST_FLEES_NEAR_DEATH` and `MA_HIT_STEAL_FLEE`.
  - **Borrowed:** a pack placed together that hunts one target, in the open (our circle).
  - **Rejected:** each dog fleeing near death (our pack breaks as one at 2 deaths, like the barracuda school) and stealing from a player's pack (ours takes only meat held in hand).
- **DCSS**, `mon-place.cc`, the band table (`BAND_JACKALS`, 1–4 jackals; `mgen-enum.h`). **Borrowed:** a band size range placed round one spot (our 3–5 round the shed).
- **Don't Starve Together**
  - *Hound/DST*: packs; a pause before and after each bite that a player can strike into; meat lying near taken as the next target; mound hounds keep within a range of their mound and go back to it. **Borrowed:** the pause (our crouch and back-off), meat as a target, the den's range. **Rejected:** timed waves (ours live at a den), swimming hounds, traps and walls.
  - *Hound Mound/DST*: a den that guards its ground. **Borrowed:** the day guard.
  - *Pan Flute/DST*: music that puts creatures to sleep. **Borrowed:** the idea behind the Músico's calming song, which the bestiary names.
  - *Pig/DST*: meat given makes a pig follow. **Rejected:** nobody befriends a feral dog; meat only buys time.

## Risks / Trade-offs

- **[Enum order]** `Behavior` and `Trigger` are saved as ints. Open PRs #248 and #249 also append to `Behavior` after NEST_GUARD. → Before this change's PR, re-read main's enum and set `perro_jibaro.tres`'s `behavior` int to PACK_HUNT's index there. A test asserts the file's behaviour is PACK_HUNT by name, so a wrong int fails.
- **[The resort gets too hard]** The hotel's careful band could fall under 35%. → The cap (3 → 2), the pause (`circle_time_s`) and the count (3–5 → 3–4) are data. Change them in that order.
- **[The bot waits all night in the water]** That costs thirst and hunger. → Measured. The bot drinks and eats before nightfall like any player.
- **[One at a time rests on tick order]** → The host advances creatures in sequence, and a test with four dogs asserts that no two crouch or dart at once.
- **[Den cells off the bot's grid could cut it off]** → The den is round the shed, which stands back from the hotel and the pool. The bot logs a give-up if a path fails.

## Bands

Measured 2026-12-14 in a frozen copy (d578ee53) with `run_bot_table`, every run pinned to the resort (`--variant=storm_family:hotel`), heading main: the pack (P) against the same seeds with the pack left out (N, `--posts-off=perro_jibaro`). Careful is `--policies=attentive --sight=11`, the veteran adds `--meta=0`.

| Lane | Seeds | P wins | N wins | Paired | Resort reached |
|---|---|---|---|---|---|
| Careful, 1 player | 1–40 | 19/40 (48%) | 19/40 (48%) | same result on all 40, same end on 39 | 29 |
| Veteran, 1 player | 1–40 | 26/40 (65%) | 27/40 (68%) | N-only win seed 6; sign test p = 1.00 | 36 |
| Careful, 4 players | 1–20 | 12/20 (60%) | 12/20 (60%) | same end on all 20 | 13 |
| Novice, 1 player | 1–20 | 0/20 | | | 4 |

- No bot died to a dog (no `perro_jibaro` cause in any lane). On the careful resort visits the dogs darted 15 times and the bot waited out 23 hunts in the shallows; the veteran saw 74 darts. Losses are thirst and hunger as on the standard resort.
- Veteran seed 6: the same path and the same resort stay give or take 9 s, then a 1,661 s stay on the final bar ending in hunger, against 62 s without the pack: one seed, inside the noise.
- The frozen copy's run bot read the brain's `bites` after its dawn reset and missed hunts begun while it was busy (a storm shelter, a duck), so its hunt and bite columns are low; 5ff87116 counts every hunt and adds the bites up across dawns. The table above reads deaths, results and darts, which the fix does not touch.
- Careful 48% is in the 35–55% band and novice 0% under 15%. The veteran's 65% is at its cap with the pack and 68% over it without: the resort's own veteran rate, as the lighthouse's and the rocky key's veterans were (noted for the next rebalance). Four players at 60% is the resort's own too (the pack moves nothing there). No tuning.
