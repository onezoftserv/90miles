# Proposal: ramon-manglar

## Why

Since the island 3 fork (`el-manglar`, #240), about half of all runs reach the mangrove key as island 3 instead of the first reef. Ramón's traps' favour (`las-nasas`) lives only on the first reef (his island-3 rule names `reef_traps`), so in those runs he never stands on island 3: *Las nasas* and La Esperanza II's ride cannot happen, and the first time the party meets him is on the last island, where he asks for traps that lie nowhere. Lobsters shelter in mangrove roots as well as on reefs, so the favour fits the mangrove without new art or items.

## What Changes

- **Ramón on the mangrove key.** A fourth spawn rule in `npcs/ramon.tres`, after his other three (which keep their places and indexes): island 3 only, chain `mangrove_maze`, beside the hardwood hammock (`hamaca_dura`, a POI every mangrove has and the key's dry ground, where a fisherman would camp; nobody stands in the roots).
- **His traps by the roots.** The rule lays the same favour (`ramon_las_nasas`): four `nasa_de_ramon` in the shallows beside the mangrove, within 14 tiles of him and 4 apart, hauled in his set's hold, and the reef rule's own moray row (two morays, each 2 tiles from one of the first two traps). FavourLays' fallbacks (without the side terrain, then without the spacing) apply as on the reef.
- **Lines that fit both.** The three trap lines that named the reef (`ramon_las_nasas_offer_1`, `ramon_las_nasas_active_1`, `ramon_watched_ramon_las_nasas_offer_1`) now say "in the shallows close by", in both languages. The other lines already fit.
- Nothing else changes: the reef keeps its rule, the cove and last-island rules lay nothing, and the islands thread's chain and generator are untouched.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `npcs-dialogue`: ADDED "Ramón on the mangrove key".

## Impact

- Data: `game/resources/npcs/ramon.tres` (a fourth spawn rule and its trap row), `game/resources/dialogue/ramon_talk.tres` (three lines reworded in Spanish and English).
- Code: none.
- Tests: new `test_ramon_manglar.gd` (the rule and its lays, the lines, every sampled mangrove, and one offline player through the shell on a journey of four whose island 3 is the mangrove); re-pins in `test_trade.gd` (Ramón has four rules) and `test_las_nasas.gd` (only the island-3 rules lay).
- Solo: one player does it all; nothing needs a teammate.

## Out of scope

- A condition that reads the island's chain (`ConditionData.Kind.CHAIN_IS` is still not interpreted): neutral lines do the job without it.
- Ramón on the rocky key or the lighthouse (island 4 forks): his traps' island stays island 3.
