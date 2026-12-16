# Design: las-gaviotas

## Context

See proposal.md for why. The pieces this builds on:

- **The seagull** (`creatures/seagull.tres`, brain `SwoopSteal`, creatures-ai "Seagull swoop and steal") perches at its `nest`.
  - By day it swoops on the nearest food within its 8-tile sight of the nest: a food pick-up on the ground (`CreatureWorld.food_pickups`), or the first food slot of a player on land (`Inventory.held_food`).
  - It takes one, flees for 30 s (`steal_interval_s`) and comes home. What it carried is gone when it perches.
  - A player within 2 tiles who interacts shoos it for 30 s (its INTERACT counter). A blow does the same (`on_struck`).
  - At night it only perches. A carried *Pluma de galleguito* makes it ignore that player.
  - Its own spawn rule stands 2 at each nest palm on a sandbar (`anchor` NEST_PALM). Generated islands have no nest palms (el-faro's non-goal).
- **Creature posts** (`CreaturePosts`, `creature_posts.tres`, creatures-ai "Posts rolled per island" and "Posts round a POI") stand a creature at a cell after the island is built, with its nest at that cell.
  - A rule may name chains, a count and a POI to stand within some tiles of.
  - Every rule rolls on every island in table order, so a rule appended last moves no other post.
- **The old garden** (`pois/old_garden.tres`) stands at its anchor on scrub. Within 2–3 tiles of it lie two mangoes (`respawn` DAILY: back at dawn), two sea grapes (never back) and an aloe (not food). It stands on every lighthouse key, the dark one included (`apagado` changes the keeper and the well, not the ground).

## Goals / Non-Goals

**Goals:**

- The garden's gulls of ISLANDS §6, on every lighthouse key, as data.
- A price on the garden's free daily meal that a player can pay with care (being there, shooing), not with health.
- No other island's posts move. The run bot keeps its food out of their reach as it does at nest palms.

**Non-Goals:**

- A new creature, or new gull behaviour: eggs, pecks, the "swarm of 4" in `docs/BESTIARY.md`. Gull colonies already stir and swarm (noisy-nests).
- Gulls in the generator's palms (nest palms on generated islands).
- The dawn patrol that passes the lighthouse without stopping: a change of its own, next.
- The noni and the grapefruit of the doc's row: not built by el-faro, and still not.

## Decisions

**D1. A posts row, appended last.**
- In `creature_posts.tres`, after the lionfish's row:
  - `seagull`, chance 1, from island 1;
  - chains `lighthouse_caridad` only;
  - count 2, within 3 tiles (Chebyshev) of `old_garden`;
  - on scrub, beach, dune or rock, at least 4 tiles walked from the landing, clear of anything that stands by 1 tile.
- The rule names the chain, not a variant, so the dark lighthouse has the pair too. An abandoned garden has gulls all the more.
- Measured on lighthouse keys at island 4, run seeds 1–60, standard and dark: every key stands both gulls. They stand 3 tiles from the garden's anchor on 101 of 120 posts and 2 tiles on 19, never on a fruit's cell or beside one. With 2 tiles of room they missed on 6 keys of 60, so the room is 3.
- **Why posts:** the seagull's own rule anchors at nest palms, and a generated island has none. The posts table already stands creatures round a POI with their nest where they stand (la-piedra, la-jauria). A row at the end is the one place a new post moves no old one.
- **Why two:** the sandbar's nest palm holds two, and one alone would be gone for 30 s after each theft, leaving the garden open half the time.

**D2. What they take, unchanged.**
- The seagull's numbers stay as they are: 8 tiles of sight, one item per swoop, 30 s away, 30 s for a shoo, nothing at night, no harm.
- From the garden that means the mangoes and the sea grapes, and any food the party drops within 8 tiles. A player who eats there loses the food in hand. The aloe is not food, and packed food is never taken.
- The mangoes come back at dawn, when the gulls wake. Unless someone is in the garden at first light, the pair eats them within the first minute. A party that wants them sleeps nearby, comes early and shoos, or gets there first on landing day.
- **Why unchanged:** the doc's row says "Gulls", and the seagull is already the game's gull. New numbers for one garden would be a second gull to learn. The lighthouse keeps its "Few" threats, since a gull never hurts anyone.

**D3. Run bot.**
- `_gull_safe` already keeps the bot's eating 9.5 tiles from a nest palm (the island-pressure bot's rule). It now also keeps it 9.5 tiles from the nest of every creature with the `SwoopSteal` brain on the island that does not nest at a nest palm. That is the garden's pair, and also the gulls a stirred colony calls out (noisy-nests), which nest at their colony: from island 2 on half the islands' beaches, and round the rocky key's bird colony. A sandbar's gulls nest at palms and stay with the palm rule.
- The colony's gulls were found by the bands (D6): a four-player run on the coast cay parted from the bed's tree there, and a probe showed the bot now eating away from a stirred colony's swarm. They steal food as the garden's pair do, so the bot keeps the rule for them: a careful player eats away from any gull.
- Under `--events` the bot notes each walk out of a gull's sight to eat (`<item> eaten out of the gulls' sight, <n> tiles off`); the note changes nothing in the run.
- The bot does not shoo and does not keep watch at dawn. It picks up what the gulls left. So the bands show the price of the gulls for a player who does not know them, the harder case.

**D4. Words.**
- The seagull's album description: "Anida en las palmas y al lado del jardín del faro…" / "It nests in the palms and beside the lighthouse garden…". The hint is unchanged.
- `docs/BESTIARY.md` seagull section: a sentence on the lighthouse garden's pair. `docs/ISLANDS.md` §6: "Built as" gains the gulls, and "Not yet" keeps only the dawn patrol.

**D5. Network and solo.**
- Creatures are the host's and reach every peer by the creature sync. A pick-up's count goes to every peer by `CountSync`: a mango taken by a gull leaves every screen.
- Solo needs nothing more: a lone player shoos, picks first or keeps watch.
- The posts' dice are the island's own stream (run seed and layout id). So host and joiner place the same pair, and runs differ.

**D6. Bands.**
- Heading the lighthouse (`--heading=lighthouse_caridad`), the bed's tree against this one, with the same seeds: careful 11/20 → 12/20, veteran 7/10 → 7/10, four players 5/10 → 7/10, novice 0/10 → 0/10. The same path on 45 of 50 seeds, the same run on 29.
- The shipped journey (the first offer at each fork, the default heading), with the same seeds: careful 12/20 → 12/20, four players 6/10 → 7/10. The same path on 28 of 30 seeds, the same run on 21.
- A run parts where the bot first meets a gull it now eats away from: on landing at the lighthouse, or earlier beside a stirred colony (D3). The four-player heading's two gains (seeds 2 and 3) were lost on island 6 before and won after, on the same path: a bot that keeps its food plays the last islands a little fuller.
- Losses over the six lanes, before: thirst 23, drowning 11, stalled 2, hunger 1, raid crab 1, rock 1. After: thirst 19, drowning 9, hunger 4, land crab 1, reef shark 1, rock 1. No script error in any log.
- Nothing tuned. The gulls take food, so they can only make the lighthouse harder for a player who does not guard it; the gains are the bot's new care (D3) at every gull, not the garden. The lever named before (one gull instead of two) would make the lighthouse easier, so it is not used.
- The shipped journey was over its targets before the gulls (careful 60%, four players 60%) and stays over (60% and 70%), as the reparto and the bed measured. Noted for a rebalance once the lighthouse's dawn patrol, which brings the cutter, is in.

**D7. References.**
- **Don't Starve Together**, *Gobbler* (wiki): a bird that turns up at berry bushes and eats the berries and other fruit it finds, flees when anyone comes near, and sleeps at night. **Borrowed:** a pest bound to a food source that regrows, which eats it unless the player gets there first, and rests at night. **Rejected:** fleeing on sight (ours stay until shooed or until they have stolen) and coming out of the bush (ours nest beside the garden all stay).
- **Brogue CE**, `Combat.c` `specialHit()` with `MA_HIT_STEAL_FLEE` (the monkey): steals one item and flees, and killing it gets the item back. The seagull already borrowed the steal and the flight (creatures-ai). **Rejected** again: a gull eats what it took, so there is nothing to win back.
- **Shattered Pixel Dungeon**, `actors/mobs/Thief.java` `steal(Hero)`: theft as the creature's whole purpose, then flight. **Borrowed:** none new. **Rejected:** a thief that hunts the player. Ours goes for food, not for people.
- **DCSS**, `melee-attack.cc` `mons_apply_attack_flavour` (`AF_STEAL` → `monster::steal_item_from_player`): theft as an attack flavour. **Rejected:** our gulls never attack. A swoop is not a hit, and it never takes from the pack.

## Risks / Trade-offs

- **The lighthouse's mangoes are mostly the gulls'.** The pair eats them at dawn unless someone is there. → That is the doc's "Gulls" and the price of the garden. A careful player sleeps in the garden or shoos at first light, and the well keeps the island's water free. The bands (D6) say what it costs a bot that never guards.
- **Gulls and the dark lighthouse.** No Caridad, a broken well, and now gulls in the garden: the dark key is harder. → Measured in the lighthouse lanes, which draw the dark key on its share of seeds.
- **Tests that pin the end of the posts table.** Three tests list the rows after theirs (`test_la_cantera`, `test_la_jauria`, `test_la_desembocadura`). → Each gains `seagull` with a dated comment.
