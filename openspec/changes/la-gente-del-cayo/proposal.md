## Why

`docs/CHARACTERS.md` lists four minor people nobody built: *La señora del cayo* on the first cay, the two women of the sunk tour boat and *El turista*. `docs/ISLANDS.md` names their places too ("La señora's camp, 50% chance", "Las jineteras and El turista are here").

## What Changes

- **La señora del cayo** stands by a palm on half the runs' sandbars. She gives a cup of rain water for a story; the party has three to tell, each once.
- **Yamilé and Suset** stand by the sunk tour boat on the mangrove key. Yamilé asks for a tarp and, for it, shows the party the whole key: it is charted on everyone's map and its ways out are found.
- **El turista**, Gary, stands with them. For a coconut he lends his satellite phone for a minute: 12 Ánimo to every player.
- An NPC's rule may roll its chance (`rolled`), and an effect may show an island's hidden routes (`REVEAL_ROUTES`).
- **Solo:** all of it works with exactly 1 player, offline: one player can tell the three stories, bring the tarp and the coconut, and gets the map, the routes and the Ánimo.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "A rolled chance", "La señora del cayo", "The people of the tour boat".
- `escape-routes`: ADDED "Someone who shows the ways out".
- `ui-shell`: ADDED "Someone drew you the island".

## Impact

Four NPC files, their dialogues, libreta lines and looks (existing parts, no new art); `NpcSpawnRuleData.rolled`, `NpcPlacement`, `NpcKeeper`, `EffectApplier`, `EffectLine`, `IslandRoutes`, `MapKeeper`, `MapTuning`. No message is added: people, flags and found routes already reach every peer.
