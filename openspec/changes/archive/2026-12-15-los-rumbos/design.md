# Design: los-rumbos

## Context

See proposal.md for why. The journey is data (`journey.tres`, la-travesia): six stops, island ids by index, miles 0, 6, 20, 35, 50 and 66, the ramp from island 3 (stage = index − 2) and three acts. `IslandTravel.next_id()` reads the journey's next island for an island on the journey. Generation is a pure function of (run seed, chain, index) (island-generator), so the host and every client build the same island from the same id and index, and a client asks the host for the text when its hash differs. `prepare_next()` starts generating the next island on a worker thread as soon as it is known.

The owner's 2026-12-13 list asks for the missing island types and branching between islands. This thread builds them one PR at a time: this change (the frame), then the lighthouse (`el-faro`, the first real fork), mangrove, rocky key, final approach, storm key with the hurricane night, shipwreck reef.

## Goals / Non-Goals

**Goals:**

- Forks in the run, dealt by the run seed, chosen by the party, the same on every peer and with exactly 1 player offline.
- No change to a run on the shipped journey until a change adds a fork to it (reef hashes, shapes, NPC places and the run bot's runs stay as they are).
- One message per choice on the wire; nothing for the deal.

**Non-Goals:**

- New chains, their art or their content (the next changes).
- Splitting a party between two islands.
- A map screen (the libreta's route marks the forks from `el-faro` on, when the lighthouse can show them).

## Reference games

- **Dungeon Crawl (DCSS)**, `ng-init-branches.cc` `create_brentry()` and `branch.cc` `random_choose_disabled_branches()`: at the start of a game the seed deals each branch's entry depth from its range and keeps one branch of each swap pair ("You will get one of Shoals/Swamp and one of Spider/Snake"). The player chooses by which stairs they take. **Borrowed:** the run seed deals what each stop offers, once, from a pool with weights, and the player's choice is where they go. **Changed:** a stop offers its islands as a fork the party chooses at, not a branch it may visit and leave; a raft does not come back up the stairs.
- **DCSS**, `dgn-overview.cc` (`_get_branches`): the overview lists the branch entries the player has seen. **Deferred** to `el-faro`: the lighthouse's top shows the forks ahead and the libreta's route marks them.
- **Shattered Pixel Dungeon**, `Dungeon.newLevel()`: the main line (branch 0) is a fixed region per depth (sewers, prison, caves, city, halls), and the side levels of branch 1 (the blacksmith's mine, the vault) are detours that come back to the same depth. **Rejected** as the run graph: no choice of region. **Kept:** depth sets difficulty, so the ramp stays by island index whichever island a fork takes; SPD's side levels are what the secret cay already is (off-graph, no index).
- **Brogue CE**, `RogueMain.c` `startLevel()`: one level per depth, a straight line. **Rejected.**
- **Don't Starve Together**, wiki "Steering Wheel" and "Floating Platform": whoever turns the wheel steers the boat for everyone aboard; there is no vote. **Borrowed:** anyone turns the heading, and the last turn stands. **Rejected:** a manned station that pins a player (docs/REFERENCE_DST.md "Steering wheel" already rejects it for the crossing): the post is a short hold, then the player walks on.

## Decisions

**D1. A stop is a pool; the run seed deals its offers.** `JourneyData.stops` holds one `JourneyStopData` per island in `islands` (options, weights, `offered`, default 2); empty (or not one per island) keeps the journey a line, so the shipped file and every test journey stay as they are. `Journey.offers(index, run_seed)` draws `offered` distinct options by weight, in integer thousandths so no float decision differs between platforms, without replacement, from `IslandSeeds.rng_for(run_seed, index, &"journey", 0, &"rumbos")`, a stream no island uses. It depends on nothing but the seed and the index: every peer, a joiner and a later change's libreta deal the same with nothing sent, and a choice at one fork never changes what a later fork offers. The first offer is the one a party heads for when nobody turns the post. Run seed 0 (tests and dev scenes, as for the parajes) deals the main line first, then the pool in order.

**D2. One heading per fork, the party's.** `IslandTravel.headings` (stop index → island id) is the host's; `turn_heading` cycles to the fork's next offer and sends it to every peer (`_heading_set`, reliable, authority, call_local). `next_id()` at a fork is `heading_for(index + 1)`: the heading while the run is offered it, else the first offer. Every crossing that leaves goes there, by any route, because a session runs one live island (`_clear_level` frees the island and everything on it), and splitting a party between two islands would need two. A joiner reads the headings (one id per stop as a `PackedStringArray`) and the hold (0 or 1) in the world state; `checked_world_state` takes them with a size bound and the client drops any id the stop cannot hold.

**D3. Anyone turns it; the last turn stands.** No vote, no owner: a party talks, and a vote would block the player alone (the solo rule). A hold of 0.6 s at the post turns it once; the prompt shows the heading now, and the board flips left and right with each offer so the turn shows. Solo: the lone player turns it, the same rule.

**D4. The heading holds once a crossing has left.** The first crossing that leaves an island (IslandRoutes' `route_started`, on every peer) holds its heading until the next island; `_load` frees it again. Whoever stays behind to build a second raft lands where the first raft went, which is the only island the session can hold. The post goes disabled, and whoever is still ashore reads where the party went.

**D5. Where the post stands.** The free dry cell nearest the raft site, at least 3 cells from it (clear of the raft's drawing), from the cells a player can walk to from the landing (`NpcPlacement.free_cells`); ties to the upper, then the left cell. An island with no raft site uses its solo spawn, then its landing. It is a pure function of the built island, so every peer puts the post on the same cell with nothing sent, and `NpcKeeper` adds it to the cells no NPC stands on. The post is a session child named `RumboPost` (the island's furniture: `_clear_level` frees it at the next travel); `RumboKeeper` puts it there, removes it when no fork lies ahead (a client that learnt the run seed late), and keeps its look on every peer.

**D6. What the party knows.** On landing, after the travel fade (3 s), the notice row names the offers ("Más pa'lante el rumbo se parte: A o B. La flecha al lao de la balsa dice pa' dónde."), paged two rows at a time like a route's hint. A turn is told to every peer with the turner's name ("Rumbo: …" to the turner); a joiner hearing the host's headings is told nothing. Islands are named by their content files (`Journey.island_name`). The libreta's route keeps its "Milla n" marks in this change: the names do not fit its column, and `el-faro` marks the forks there when the lighthouse can reveal them.

**D7. Reef shapes by the pool.** `IslandShapes.row` gave a card only to the journey's islands of the chain. At a fork, whether the stop is the chain's depends on the party; a stateless deal cannot ask. It now gives a card to every stop whose pool holds the chain (`Journey.holds`), so the reefs of one run still take different families, a stop the party skipped spends its card, and the shipped journey (no pools) deals exactly as before: the reef hashes pinned in tests do not move.

**D8. Captures.** A release lands the party where it was heading (`release()` reads `next_id()`). A restart replays the previous island the party stood on (the history), whichever offer that was; its own fork ahead is dealt the same and starts unheld.

**D9. Every path is 6 islands.** The spec allows 6–8. Six keeps the 90 miles, the miles of each stop, the three acts and the ramp's stages, and so la-medida's bands and the run bot's measures stay comparable. The graph the next changes ship (each change adds its chain to a pool and measures): island 3 from reef, mangrove and rocky key; island 4 from reef, rocky key, lighthouse and mangrove; island 5 from storm key and shipwreck; island 6 the final approach (the last sandbar, mile 70, from which the Strait leaves).

## Risks / Trade-offs

- **A party that splits on the choice.** Two players can turn the post back and forth. The last turn before the first raft leaves stands, and the line names who turned it; a party settles it by talking, as at a DST wheel.
- **Stateless deal, stateful choice.** If a later change made a stop's offers depend on an earlier choice (a lighthouse that opens a stop), the deal would need the headings. Not needed for the graph in D9; a change that wants it adds the earlier headings to the stream's input.
- **An NPC and the post.** NPCs avoid the post's cell; other keepers' finds (caches, heavy loads) do not know it. A find under the post is still picked up (the picker takes the nearest); none has been seen.
