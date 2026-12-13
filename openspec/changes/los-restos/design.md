# Design: los-restos

## Context

`IslandTravel.arrival_integrity` takes the landing's lashing wear off the sturdiest intact raft (`_beached_result`); at 0 the raft is lost and `_load` neither beaches it nor restocks its cajón, whose stacks `_take_cargo` drops. Since tuning-pass-2 a raft that set out whole keeps at least 10 (amarras-que-aguantan); any other raft that comes ashore under the wear vanishes. The raft site is a synced `BuildSite`: the host pushes its deposits to every client and a joiner asks for them, so anything the host puts in reaches every peer without a new message.

## Decisions

- **Only a raft the landing took.** Salvage needs a raft that ended its crossing intact (`_beached_result` not null: a raft route kept on arrival, not broken, not carried past) and a wear that took it to 0. A raft the sea broke is lost with its cajón as before ("the sea took it"); the wreck floats of el-salvavidas already give its riders its tubes at sea.
- **Decided in `travel`, laid in `_load`.** `travel` computes the kit before it sends the travel (the host's own `_load` runs inside that call) and `_load` takes it and clears it first thing, so a capture's restart or release, a joiner's follow and a client's load find none: only the landing `travel` started salvages.
- **Into the site, not loose.** The kit goes into the fresh site as inputs already in (`BuildSite.put_in`, never past what the site asks, raised to and never lowered), so it shows on the site's progress and the raft chip without a pick-up hunt, and the sync carries it to clients and joiners. 2 tubes, 3 of 6 driftwood and 1 of 3 ropes: the tubes are the scarce part on a reef; the rest and all 120 s of work stay to do, so a worn raft still costs the rebuild's work and half its wood.
- **The cajón's load comes ashore.** The raft came ashore, so its locker did too: each stack lies on its own land cell round the site (`salvage_cells`: the land cells a player walks to from the site, nearest first), with its uses (`WorldItem.uses_left`) and freshness (new `WorldItem.spoil_left_s`, read on the take, so nothing rots back to fresh). A sealed bundle comes out opened, its stacks loose and its cloth beside them, as `Inventory.open_bundle` gives. The fittings and the stove are part of the raft and are lost with it.
- **One notice on every peer.** The host emits `CoopSession.raft_salvaged` and sends `receive_raft_salvaged` after the travel, on the same reliable channel, so a client hears it after it loads; the HUD shows the line for 6 s, longer than the travel fade it starts under. The host never sends prose.
- **Rejected.** A beached wreck at a low integrity to mend (it would extend the whole-raft floor to every raft and keep fittings, removing the penalty tuning-pass-2 chose); loose pick-ups on the beach for the kit (a hunt with nothing to decide); salvage from a broken raft on the next island (its pieces are at sea).

## Reference games

- Don't Starve Together, wiki page "Boat": a boat that sinks leaves some of its own makings and part of what was built on it. Borrowed: a lost vessel leaves part of what it was made of. Ours differs: only a raft that reached the beach, and it goes into the next build.
- Shattered Pixel Dungeon, `Bones.java` `Bones.leave` and `Bones.get`: what a lost hero carried is found again by the next one. Borrowed: a loss leaves something to find, not nothing.
- Brogue CE, `Monsters.c` `makeMonsterDropItem` (with `Grid.c` `getQualifyingPathLocNear`): a carried item is put on the nearest cell a walker can reach that holds no other item. Borrowed: one stack to a reachable land cell, nearest first.
- DCSS, `mon-poly.cc` `monster_drop_things` (called from `mon-death.cc` `monster_die`): everything a monster carried drops where it went down, as it was. Borrowed: the cajón's stacks come ashore with their uses and freshness.

## Risks

- Careful solo runs win more often (fewer raftless thirst marches); the late-game re-tune measures it. The kit is data (`CrossingTuning.salvage`), so it can shrink without code.
- Party scaling: the kit is the same for any party; the site's crewed recipe may ask more, so a bigger party still has more to find.
