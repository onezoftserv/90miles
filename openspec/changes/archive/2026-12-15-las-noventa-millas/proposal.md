# Proposal: las-noventa-millas

## Why

The owner's list of missing v1 pieces (2026-12-13) names the final approach among the island types (`docs/ISLANDS.md` §9): no real island, a sandbar twenty miles from Key West that the tide leaves dry for a while and then swallows. The party has one tide to fix what it has and one night to cross. Today the run's sixth island is one more reef: the last stop before the Straits feels like the ones before it, and the fields the chain data already holds for it (`ChainData.submerged_at_high_tide`, `ChainData.time_limit_s`, the `TIDAL_SANDBAR` rule, the `FINAL` family) are read by nothing. This change builds the final approach as a generated chain and makes it the sixth island of every run.

## What Changes

- **A new painter, `FinalBarPainter`** (layout rule `TIDAL_SANDBAR`): the reef's landmass steps with a thin, bent spine make a low crescent of sand; every land cell is beach; a wide flat of shallows rings it, then deep water. No dunes, no rock, no plants.
- **A new chain, `final_sandbar`** (family final, final band, the run's last slot): the flotsam on the sand (six pieces of driftwood, nothing else), and on half the islands *el pilote*, a concrete piling from an old bridge standing in the shallows six tiles off the bar, with an official board bolted to it that rules on whether a piling counts as land. No palms, no water, no shade, no creatures. The raft is the only way off (under sail or on the Gulf Stream when those hold).
- **The last tide.** On a chain whose land is submerged at high tide, the island's tide keeper floods the bar instead of turning the day's tide: from the landing, at half, three quarters and all of the chain's time limit (360 s, one tide), the sea covers the sand ring by ring from the water inward, until no sand is left. Players on flooded cells swim; fires there go out; what lies on the sand stays where it lies, in the water. The host keeps the clock and tells every client each step.
- **The tide takes the bar.** At the last step the raft leaves with every player still on the island who can board, ready or not: no refusal line, no patrol sight, nothing spent. With no raft standing, nothing leaves, and the build site still works in the water.
- **A landing with no raft.** A chain may name a kit its build site holds when the party lands with no raft at all (after a swim or a carrier's ride): the final bar's site holds two tubes and three ropes from someone else's raft, so its six pieces of driftwood finish one. A solo player who reached the bar any way can leave it.
- **Telling the tide.** The tide mark beside the clock shows the flood (rising, a pip for each step left, orange on the last); the player's own bubble says each step's line and the weather window shows its hint; the norte's lines stay quiet on a flooding island (its effects still hold).
- **The glow.** On the final approach, at dusk and night, a warm glow lies on the north edge of the screen: Key West, twenty miles off. Drawing only.
- **The journey.** The sixth stop is the final approach on every run (`journey.tres`: island 6 `final_sandbar`, mile 70; island 5 moves to mile 52 so the last leg stays the longest).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The final bar painter", "Final approach contents", "Offshore POIs", "A POI's sign", "A kit for a landing with no raft".
- `weather-daynight`: ADDED "The last tide".
- `escape-routes`: ADDED "The tide takes the bar".
- `ui-shell`: ADDED "Telling the last tide".
- `art-pass`: ADDED "The piling" and "The glow of Key West".
- `journey`: ADDED "The final approach at island 6".

## Impact

- Data: `chains/final_sandbar.tres`; POIs `resaca_del_banco` and `el_pilote`; `journey.tres` (island 6, mile 70); `tide_tuning.tres` (the flood's steps, lines and hints); the piling's sign look.
- Code: `FinalBarPainter` (new), `IslandGenerator.PAINTERS`, `PoiPlacer`'s `OFFSHORE` placement, `PoiData` sign fields and `IslandLayoutWriter.emit` writing them, `TideKeeper` (the last tide), `IslandRoutes.force_out`, `SandbarIsland` (the forced departure, the raftless kit, the glow), `ChainData.raftless_kit`, `TideMark`, `NorteWatch` and a new `FloodWatch`, `KeyWestGlow` (new).
- Tests: `test_las_noventa_millas.gd` (generation over seeds, the rings, the deal), `test_las_noventa_millas_solo.gd` (1 player, offline: the bar floods step by step, fires go out, the raft leaves with the player at the last step, the piling's board, a raftless landing builds a raft from the bar), `test_las_noventa_millas_net.gd` (the flood and the forced departure on host and client, a joiner reads the flood); the tests that read island 6.
- Docs: `docs/ISLANDS.md` §9, `docs/GAME_DESIGN.md` run length, `TASKS.md`.
- No new autoload. Solo: the bar, the flood and the forced departure work with exactly 1 player offline; nothing needs a teammate.
