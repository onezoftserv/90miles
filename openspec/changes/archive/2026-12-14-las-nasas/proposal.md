# Proposal: las-nasas

## Why

`docs/CHARACTERS.md` gives Ramón three quests. *La foto* is built (`la-foto`) and *El trato* is the cove boat (`la-caleta`); *Las nasas* is the one left: "pull 4 lobster traps from the reef (eels and barracuda). Reward: rope ×3 and a ride to the next island." It is also what he wants most ("someone to help him pull his traps (his back is gone)"). Today his first reef has one small favour (`ramon_la_nasa`, two driftwood for a trap) and no boat; nothing lets an NPC ask for a second favour in turn, lay what a favour asks for, or give a ride as a reward. The data model names that last piece (`EffectData.Kind.GRANT_ROUTE`) and nothing reads it.

## What Changes

- **Favours asked in turn.** A favour after the first that has `<quest>_active` lines is asked in turn: once every favour before it in the NPC's list is done, the NPC offers it (its `<quest>_offer`) right after paying the one before, or on the next talk of a player who has not heard it; from then on that player's talks close with its `<quest>_active` while it is open and its `<quest>_after` once done. A favour with no `_active` state (*La foto*) keeps la-foto's rules: it is only taken by hand.
- **What a favour lays.** A spawn rule may lay things around its NPC for one of his favours (`NpcSpawnRuleData.lays`, `lays_for`): the first time that favour is asked on an island where the rule stands him, and again when that island loads anew while it is still open, the host lays its ITEM rows as pick-ups (the harvest hold of their set, as POI loot) and its CREATURE rows as creatures beside the items laid before them. A favour never asked lays nothing, so an island whose NPC nobody talks to keeps its loot and creatures (the run bot never talks).
- **A ride as a reward: `GRANT_ROUTE`.** The effect offers a route on the island from then on. Paid by a favour, the NPC carries it by name (`IslandRoutes.carriers`): his boat comes to the shore water nearest him on every peer and a joiner, takes one boatload, and he sails with it (la-caleta's rules). An island that loads anew keeps a route granted on it.
- **Las nasas.** On the first reef, once *La nasa* is paid, Ramón asks for his four traps: four `nasa_de_ramon` (a new item with a hand-drawn icon, heavy, four to a slot) lie in the shallows at the reef's edge within 14 tiles of him, each a 4 s pull, and a moray lies 2 tiles from each of the first two. Handed the four, he pays rope ×3 and La Esperanza II (`esperanza_nasas`, a new route: his boat with no price, three riders, one boatload) for the next crossing.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `npcs-dialogue`: ADDED "Favours asked in turn", "What a favour lays", "Las nasas".
- `escape-routes`: ADDED "A route granted by an effect".

## Impact

- Data: `NpcSpawnRuleData.lays` and `lays_for`; new `items/nasa_de_ramon.tres` (and its icon), `routes/esperanza_nasas.tres`; `npcs/ramon.tres` (*Las nasas*, the first reef's lays), `dialogue/ramon_talk.tres` (offer, active, done, after and prompt lines), `crafting_tuning.tres` (the traps' hold); `SpawnEntryData` doc (CREATURE rows in a rule's lays).
- Code: `NpcTalk` (favours asked in turn), `NpcKeeper` (GRANT_ROUTE paid by an NPC, a route granted on an island again on its next load), a new NPC role `FavourLays` (the lays), `IslandRoutes` (`grant`, every peer and a joiner), `EffectApplier` and `EffectLine` (GRANT_ROUTE), `CreatureSpawner.spawn_at`.
- Tests: `test_las_nasas.gd` (pure: asked in turn, the lay cells, the grant), `test_las_nasas_solo.gd` (one offline player through the shell: *La nasa*, the ask, the traps and morays, the pull, the hand-over, the boat, the ride to island 4, Ramón gone), `test_las_nasas_net.gd` (a client is asked and pays; every peer has the boat; a joiner is told; a client cannot grant). Re-pins where Ramón's favours are counted.
- Solo: every rule works with one player; nothing needs a teammate.

## Out of scope

- A trap opened for its lobster, a Pescador's quicker pull, anything remembered between runs. The barracudas are the reef's own schools (`picua`), not laid. The companions thread's player fishing traps are a different thing and are not touched.
