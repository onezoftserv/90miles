# Design: lo-que-flota

## Context

The three items work today (`la-chismosa`, `bengala`); only their sources are thin. POI loot (`SpawnEntryData`) already supports a `chance`, a placement group and no respawn, and the crossing's flotsam table takes any item id. So this is data only.

## Decisions

### D1: Append to the flotsam table, never insert

`CrossingPlan` and the wire name a flotsam piece by its index in `flotsam_items` (`CrossingPlan.from_array` checks the index against the table's size). Inserting would rename every piece after it for a peer on an older build mid-session. Appending keeps the first twelve where they were.

### D2: A quarter of a coconut

The table's other gear (inner tube, plank, hardwood) sits at 0.5. These three are rarer finds than a tube, and each is a tool, not a material, so 0.25 each: about 2 in 100 pieces, so a typical crossing of 10–20 pieces shows one of the three about every second crossing.

### D3: The dry lamp, not the lit one

A chismosa is a glass bottle with a wick and kerosene. One that went in the sea or sat on a wreck has none left, and the bidón fills it. The caches already lay `chismosa_seca` for the same reason.

### D4: Which wrecks

- The tour boat (`lancha_turistica`): a motor boat that carried people must carry flares; the flare's text is "a lifeboat flare, one of those nobody handed back". Always one.
- The empty raft (`balsa_vacia`): balseros cross at night with a chismosa for the raft (`raft_farol`). Always one, dry.
- The flotsam line: what the tide brings is chance, so a drum and a flare at 0.25 each, laid once.
- Not the capsized skiff (`esquife_varado`): its route already lays a drum for its repair (`esquife.island_finds`), and a second there would halve that route's search. Not the freighter's hull: it is still in review (PR 258) and can take a drum in that change or after.

### D5: Laid once

The flotsam line's old rows come back after a squall (`respawn = 1`). The new ones don't: a drum or a flare every squall would make the beach a supply depot and move the night and the patrol's balance.

## Reference games

- **Don't Starve Together**, ocean flotsam: "Flotsam" and sunken chests mix tools with materials, rare beside common.
- **Brogue**, "Mixed item library" vaults: a tool among the junk is what makes a cache worth opening.

## Risks

- Seeds move: any test or notes that pinned an island's pickups to a seed may need its numbers re-checked. The full suite says which.
- The waterspout and sargassum work (90 Millas backlog thread, nobody's branch yet on 2026-12-14) will add to the same crossing tuning file; the flotsam rows are a separate pair of lines.
