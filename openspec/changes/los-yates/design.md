# Design: los-yates

## Context

- `wreck_freighter` (el-carguero) is the reef painter's long rocky key on a 96×72 grid, 1,300–1,700 land cells, with a ring of shallows 5 cells wide, always at island 5 (the fork's third chain). It has no shape family and no growth row, so its long axis always runs east to west and the lee beach the party lands on is at its west end.
- A chain variant may name its own signature POI, POIs, routes and generator numbers (el-faro-apagado, la-cantera, el-hotel, la-boya); `la-desembocadura` and `el-hoyo-azul` paint with painters of their own.
- Everyone in the water swims, in the shallows too, and a crouch in the water is a dive: 10 energy, 5 s at most (`MovementModel`).
- El Tigre's spawn rule puts her on island 5 of the reef and shipwreck families. She hunts any swimmer 2 or more tiles from land, over shallows as over deep water: a circle of 6–9 s, a tell of 1.6 s, 60 damage; a hit in the tell drives her off for two minutes. A creature may have a home range of its own round its post (`Creature.home_range_tiles`, la-nevera-a-la-deriva).

## Goals / Non-Goals

**Goals:** a second shipwreck reef that asks one question (which three?) with the answer visible before the risk is taken; the same island and the same state on every peer; the freighter's text and hash unchanged.

**Non-Goals:** rooms inside the yachts (the hull is another thread's); a run-bot dive rule; new balance numbers (the difficulty thread has them); the 20% empty raft (D6).

## Reference games

- **Brogue CE**, `variants/GlobalsBrogue.c` `blueprintCatalog_Brogue`, "Mixed item library -- can check one item out at a time" (`ALTAR_CAGE_OPEN` altars whose items are keys to the room): **borrowed**: every prize is in sight and identified, and taking what you may closes the rest. **Changed:** three picks of six and not one, because an island is a whole stage and a party of four shares it; and no putting back: a forced hatch stays forced.
- **Shattered Pixel Dungeon**, `levels/rooms/special/CrystalVaultRoom.java` `paint()`: two crystal chests, one crystal key: **borrowed** as the same rule told by scarcity (the bank "aguanta tres"). `PoolRoom.java` (a prize across water with piranhas in it) is **borrowed** for the guard in the water between the party and the prize; the way past is timing or a blow in her tell, not an item the level hands out.
- **DCSS**, `dat/des/portals/gauntlet.des` (arenas chosen one against another by what is seen in them): **borrowed**: the choice is made from outside, with the danger the same for all. **Rejected:** monsters shut in with each prize.
- **Don't Starve Together** (wiki pages "Sunken Chest", "Pinchin' Winch"): a sunken chest raised by a winch on a boat. **Rejected**, as in `el-hoyo-azul`: the party dives.

## Decisions

### D1. The variant is data on the chain

`yates`, weight 0.5; signature `yate_tabla`, `poi_ids` the other five, `generation_overrides` {`layout_rule`: `YACHT_FLAT`}. The yachts are placed first: the island check asks each POI's distance of those placed before it, and the yachts ask 6 where the land's POIs ask 16. `poi_count` rises by five by el-hotel's rule. **Rejected:** a chain `wreck_yachts` of its own: the fork's pool, the creature rules by family and every reader of the chain would need it.

### D2. One flat, painted after the reef

`YachtFlatPainter.paint` runs `ReefRingPainter.paint` and then:

1. **The middle:** a cell 8 from the nearest land, with that land straight north or south of it, at least 28 columns from the lee beach's middle; one draw of the land dice.
2. **The flat:** the water joined to it within 18 columns and 13 cells of the land (tapering past 11 columns) and 14 rows, so it never goes round the key's tip, 4 cells clear of the grid's edge. Its deep cells become shallows; nothing else changes, so the land count and every distance to water hold.
3. **The berths:** six cells of it, 6–10 from the land (the first at 6), within 14 columns and 10 rows of the middle, 6 apart; a round that jams is drawn again, twelve at most.

The berths leave the painter as `sites`, and a new placement, `BERTH`, reads them: the POI dice deal which yacht takes which. **Rejected:** `OFFSHORE` at a set distance (one or two rows only, and six POIs drawn blind on them jam often); scour pockets of deep water under the hulls (a shark, the floating cooler or the fishing boat could be put in one). Why 28 columns: El Tigre hears a launch from 14 tiles, so the raft's beach is never inside her round of the yachts.

### D3. A yacht is a sunken vault with a keeper of its own

`PoiData.sunken_vault` (`SunkenVaultData`: picks, dive seconds, reach, contents, the name, what is seen, the frames). `SunkenVaults` keeps all of an island's vaults together, because the rule that matters (three, then none) is the set's. `HoleDive` is not stretched to it: it counts a party's dives toward one heavy find at one hole. **`PoiData.vault_loot` / `vault_pick_count` are left alone** for the captain's chest, which is several prizes in one place.

- One dive opens one hatch, 3 s of a 5 s breath: the swim is the cost, not repetition.
- The goods go to the diver, and what does not fit floats up where they are, so nothing is lost to a full bag (`lo-tuyo`).
- Contents are fixed, not rolled: what is seen must be what is there.

### D4. The choice is made knowing

Each hull shows its goods on deck (the board, the crate, the toolbox, the furled sail, the tanks, the flares), and coming within 9 tiles of a shut yacht reads one line saying what it holds, once a stay each. The first berth is always drawn 6 cells from the land, so at least one yacht is read from dry ground. The first line of all says how it is done and that the bank takes three.

### D5. What each holds

No doc lists the goods but the surfboard. Each yacht answers one need a party has at island 5: food, tools and nails (the freighter's galley count, for the wreck repair), the sail's parts, swimming gear (which makes the next two dives safer: an order to work out), the owner's glasses and flares, and the board. The freighter's finds are split among them, and half are lost.

### D6. The son's raft stays, the empty raft does not come

The POI table says an empty raft may wash up "20% each on every ... yacht variant; never on the freighter (its raft is Ramón's son's)". The son's raft is where Ramón's photo first lies, and dropping it would leave his quest to a 20% roll on one run in nine, so it stays on both variants and the empty raft on neither, by the same "never both" rule. The watch of Yunior's uncle lies by it here.

### D7. El Tigre is given a beat, not spawned

Her own rule spawns her; once the spawner has begun, the keeper gives her the six hulls as her beat (`Creature.beat`: the places a patrolling shark swims to in turn), in order round their middle. The round is about 60 tiles, some 25 s at her speed, so its gap can be read and timed. Driven off, she comes back to it. **Rejected:** a home range round the yachts, as the floating cooler's sharks have: the first engine run showed her over only three of the six in four minutes, because a square wide enough for all six is mostly open sea. With the flat far from the raft's beach, a launch from it is seldom rammed on this variant: she has something to guard.

### D8. The club's shed

"A forced shack holds the tarp, hardwood and rope": `caseta_club` is the rental shack without its boards, on any ground, and stands only when the board is offered (its row's `starter_required`). It is the island's only roof then; without it there is none, as on the blue hole. It is drawn as the fishermen's house (`wreck_freighter:yates` in `shelter_art.tres`): with no entry the chain's own shelter, the freighter's hull, would stand over it.

## Risks / Trade-offs

- [An island with no sure shade and no galley] → the blue hole's precedent; measured below without the yachts' goods, since the bot does not dive: no lane loses to it.
- [One board for a party of four] → the design's own number; the board route takes one rider a board, so a party that wants it splits, or adds boards kept from other shacks.

## Measured

**Attempts.** Run seeds 1–100 at island 5: none is the fallback, median 1 attempt, 95th percentile and most 3, about 0.4 s an island. Ten of the hundred offer the board.

**Bands** (2026-12-22, a frozen copy of the branch with main at #492, `run_bot_table`, `--heading=wreck_freighter`, the yachts pinned against the freighter pinned, the same seeds). A run that never reaches the shipwreck reef is the same run in both, so the freighter was played only on the seeds that reach it.

| Lane | Yachts | Freighter | Of the runs that reach it | Target |
| --- | --- | --- | --- | --- |
| careful (`attentive --sight=11`), 1 player, seeds 1–40 | 21/40 (53%) | 20/40 (50%) | 14/20 against 13/20 | 35–55% |
| careful, 4 players, seeds 1–20 | 10/20 (50%) | 7/20 (35%) | 6/8 against 3/8 | 35–55% |
| veteran (`--meta=0`), 1 player, seeds 1–40 | 30/40 (75%) | 30/40 (75%) | 18/20 against 18/20 | at most 65% |
| novice, 1 player, seeds 1–20 | 0/20 | 0/20 | 0/3 against 0/3 | at most 15% |

Paired by seed: careful, two runs won only with the yachts and one only with the freighter; four players, three only with the yachts and none only with the freighter (exact sign test p 0.25). The bot never dives, so this is the island without the yachts' goods and without the risk of fetching them. The veteran is over its target on both faces alike, so it is not this island's; it goes to the difficulty thread with the rest, and nothing is tuned here. No script error in any log.

**Looked at** in the running game (`capture_islands --chain=wreck_freighter --island=5 --variant=yates`, seed 7): the six hulls read apart on the flat, the landing line names the way, and a note tells what the nearest holds.

## Since the freighter's rooms (merged 2026-12-22)

The chain now lays a ship (`ChainData.hull`) by a painter of her own. What belongs to her (the hull and its rooms, the chest, the engine room, the drowned man, the rats, Tomás, the lamp) hangs on her POI, which this variant does not place, so none of it is here and `YachtFlatPainter` still paints the plain reef key. Two things followed her chain and not her POI: `TideKeeper` closed the tide's caves (now only where she lies), and Yunior's uncle's watch moved to the drowned man (here it keeps its place by the blue raft). The landing line names the way to the yachts, as every line about something out of the picture does. `PatrolCircleStrike.call_to` (the engine room's call) and `Creature.beat` do not meet: no island has both.
