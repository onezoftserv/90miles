# Design: ladrones-de-pesca

## D1. One machine for both birds

Both birds do the same thing: wait at a station, come to a fisher, watch the wait, take a bite on a roll. They differ only in numbers and in what happens after a theft (`flees_after_steal`). So one brain, `CatchThief`, read from data, and two `.tres`. The gulls' `swoop_steal` is not reused: it targets food on the ground or in hand on a cooldown, and it would have needed a third target kind, a timing gate and a "stay after a steal" branch, which would have made it two machines in one file.

## D2. "Reel fast" is a watch time

BESTIARY's counter is "Reel fast". Shore line fishing is a hold (`food_tuning.line_hold_s` 8 s, divided by Pesca practice and the lure's 2x). The bird must hover over the fisher for its `windup_s` of the current wait before a bite can be taken; letting go starts the count again. So a lure (4 s) beats the pelican's 5 s and Pesca practice shortens the exposure; the frigatebird's 3 s means a lure alone no longer beats it, but it takes fewer and leaves. The check is on the bite (`HandWork._wait_line`, after the bait is spent), so a stolen fish still cost the bait, and a missed bite (the line's own 50%) is never stolen.

## D3. Own dice

The island's creature roll uses one shared stream (`world.rng`). A new creature with a chance under 1, or a spot drawn from it, would shift every roll after it, and the measured balance table with it. A rule with `own_dice` draws from a stream seeded with sha256("<run seed>|<layout id>|<creature id>"), the same scheme as the patrol boats' stream, and rolls its chance once per island (a miss is remembered, so a later phase does not roll again).

## D4. Replacement

`replaces_creature_ids` existed on `CreatureData` with no reader. The spawner now reads it: when a creature's rule spawns, every creature it names is removed from the island and blocked for the rest of the stay. The pelican is rolled first (ids are read in order), so on a reef where the frigatebird rolls in the pelican spawns and is taken away in the same pass; no peer ever steps it.

## D5. Counts

Its station is a random beach cell (rock as well for the frigatebird), one per island, from the mangroves on: the sandbar and the coast cays have none, so the first two islands teach the line unrobbed and a run's opening lines (the meters' voice, the first island's card) are not cut by the album's first sight of a bird standing where the players land. The line reaches two tiles and the shallows ring is two wide, so a line fisher stands in the shallows, swimming at the surface; the bird watches them there. Only a player who dives is under the water and out of its reach. Its sight of the station (10 tiles, 12 for the frigatebird) decides which fishers it notices, so fishing on the far side of the island is a counter too. `party_rate_mult_per_extra_player` is 1.0: more fishers do not bring more birds; a bird watches one fisher at a time (the nearest).

## Reference games (ideas and structure only; nothing copied or translated)

**Brogue CE: the monkey (steal and flee)**
- Borrowed: `MA_HIT_STEAL_FLEE` in `Rogue.h` and `updateMonsterState` in `Monsters.c`, where a thief that took something switches to fleeing until it is away. The frigatebird does that: its visit ends with the theft.
- Rejected: stealing on a hit. Here the theft is on the fishing bite, not on contact, so the player's counter is how they fish, not how they fight.

**Shattered Pixel Dungeon: `Thief.java`**
- Borrowed: `attackProc` calls `steal(hero)` and on success sets `state = FLEEING`; the `Fleeing` state's `escaped()` ends the encounter. The pelican is the opposite case we wanted to show: SPD's thief always flees, the pelican stays.
- Rejected: dropping the item when it is killed (`rollToDropLoot`): neither bird can be caught.

**DCSS: `AF_STEAL` (`melee-attack.cc`) and `_handle_pickup` (`mon-act.cc`)**
- Borrowed: a steal as an attack flavour (a data flag on the monster, not a separate monster class), which maps to `steal_from` / `steal_chance` in data with one brain.
- Rejected: monsters picking up items off the floor; the gull already does that here.

**Don't Starve Together** (through `docs/REFERENCE_DST.md`, "Birds landing and scattering" and "At sea: fish schools and a biting rock fish")
- Borrowed: from the wiki pages [Birds](https://dontstarve.wiki.gg/wiki/Birds) and [Puffin](https://dontstarve.wiki.gg/wiki/Puffin), birds that come only by day and dusk: the catch thieves stay at their station at night, so night fishing is a solo counter. From [Sea Fishing Rod](https://dontstarve.wiki.gg/wiki/Sea_Fishing_Rod), the idea that waiting too long at a line costs the fish: here the bird is the reason, and the lure and practice are the answer.
- Rejected: DST's ocean bird never steals fish and scatters when approached. A bird that flees from the fisher it watches would make the theft impossible to meet; ours hovers over you because the thief is the point.
