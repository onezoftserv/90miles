# Proposal: ladrones-de-pesca

## Why

`docs/BESTIARY.md` lists two catch thieves that were never built: the pelican (#32, any cove, passive, "dives on fish you are reeling in", steals 30%, counter "Reel fast") and the rabihorcado (#39, reef and rock cays 40%, steals 20% then flees, replaces the pelican). `TASKS.md` still says "Still waiting: the rabihorcado and the pelican's catch theft (fishing)", and `docs/CONTENT_MANIFEST.md` leaves both unchecked. The spec has a "Frigatebird" requirement with no creature behind it. Line fishing from the shore has no pressure on it: the wait is free. A bird that watches the wait and takes a slow catch makes the lure and Pesca practice worth something, and gives the coves a face.

## What Changes

- **A new machine, `catch_thief`** (`scripts/ai/catch_thief.gd`, behavior `CATCH_THIEF`, appended after `NEST_GUARD`). The bird perches at its station; by day a player within its sight of the station waiting at a shore line draws it to hover over them (WATCH). While it hovers within reach it counts the current wait; the count starts again when the fisher lets go. When a fish bites and the bird has watched its `windup_s`, it rolls its `steal_chance` and takes the fish (DIVE). The pelican then goes on watching (it stays and fishes beside you); the frigatebird flees for `steal_interval_s` and comes home (its visit ends). Night: it stays perched. It takes nothing but a fish off the line.
- **The line asks first** (`HandWork._wait_line`): after the bite spends the bait, a catch thief that is ready may take the fish before it is landed.
- **Two creatures**: `resources/creatures/pelican.tres` (every island past the sandbar and the coast cays, one on a beach cell, 30%, watches 5 s, stays) and `rabihorcado.tres` (reef and rock islands, 40%, on beach or rock, 20%, watches 3 s, flees 60 s, replaces the pelican). Art: two hand-drawn 24x16 sheets of eight frames, their frames, art entries, apuntes and album lines.
- **Spawner**: `replaces_creature_ids` gets its first reader (a creature that spawns removes and blocks the ones it replaces on that island), and a spawn rule can roll its chance, count and spots from its own dice (`own_dice`: the run seed, the island and the creature id), once per island, so adding the two birds moves no other creature's roll.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: MODIFIED "Behavior state machines" (catch_thief for the pelican and the frigatebird; swoop_steal is the gulls'; ambient no longer lists the pelican), MODIFIED "Frigatebird", ADDED "Pelican", ADDED "Catch thief spawning".

## Solo

One offline player fishing with a line on a cove has the pelican come over and hover. A slow wait (no lure, no practice: 8 s) loses about three bites in ten; a lured wait (4 s) is over before it has watched 5 s and loses none. Fishing at night, away from its station, or with the spear or the net loses nothing. On a reef or rock cay where the frigatebird rolled in, it watches only 3 s, so even a lured wait is exposed, but it takes one in five and then leaves for a minute. `test_ladrones_de_pesca_solo.gd` plays this for exactly one player on the solo reef island with the real HandWork and the dice injected. `test_ladrones_de_pesca.gd` holds the data, the own dice and the replacement.

## Impact

- Code: `catch_thief.gd` (new), `hand_work.gd` (the hook), `creature_data.gd` (enum), `creature_spawn_rule_data.gd` (`own_dice`), `creature_spawner.gd` (own dice, replacement).
- Data: `pelican.tres`, `rabihorcado.tres`, `creature_art.tres`, `apuntes.tres`; art in `assets/art/creatures/` and `tools/art/fixes/creatures/`, recipe rows in `tools/art/creature_sheets.json`.
- Tests: two new files; `test_creature_content.gd` re-pins the last behavior.
- No new autoload. The crossing's stern line (`scripts/crossing/`) is not touched: the birds are island creatures.
- Balance: the numbers are BESTIARY's; the run bot does not line-fish and the own dice keep every other roll where it was, so the measured table should not move. Tuning is open to the difficulty pass.

## Out of scope

- A shoo or a thrown stone to drive the bird off (BESTIARY gives "Reel fast" as the counter).
- The frigatebird at sea over the crossing's troll line.
- Catching or killing either bird.
