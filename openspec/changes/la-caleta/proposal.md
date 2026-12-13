# Proposal: la-caleta

## Why

`docs/ISLANDS.md` gives the coast cay four escape routes: the raft, Ramón's boat (a quest), the tarp sail and the Gulf Stream. Its POI table has "Ramón's cove: Ramón and *La Esperanza II*, 40%". `docs/CHARACTERS.md` gives the deal, *El trato*: "he will take you to the next island for a favor, but *La Esperanza II* holds four and he counts himself. Someone stays or finds another way." None of this is built. The coast cay offers the raft alone, and Ramón only stands on the first reef or passes the sandbar at night (`la-esperanza`, whose follow-up 5.1 this is).

The coast cay is the island with the hardest crossing ahead (the cutter on the way out) and the fewest choices. A boat for a price, with too few seats for a full party, is the kind of choice the island lacks.

## What Changes

- **Ramón's cove, on four runs in ten.** The coast cay gets a rolled route row (`la-esperanza`'s mechanism): `esperanza_ii`, chance 0.4, carrier `ramon`. When it rolls, *La Esperanza II* lies moored in the corner of the bay under the rocky point, with Ramón standing beside her. The mooring is a route start in the layout. A rolled route's start may name no POI, because the boat and the man are the POI.
- **The deal.** Ramón takes the party to the next island for three nails, "pa' la tabla de proa que se le zafó". They are the route's requirement, taken at the start from the player who boards. The coast cay's watch post holds four, so paying him competes with mending the raft.
- **Four seats, and he counts himself.** The route takes three riders (fixed capacity): the player who boards and the two nearest within the boarding radius. Anyone else stays and finds another way. Ramón's boat takes one boatload: once it sails, it is gone from the island for everyone, joiners too. The same now holds for his boat off the sandbar.
- **The crossing.** As his fishing boat: a boat of integrity 200, shark chance and squall damage halved, 60 to 75 s, at any hour. A launch the patrol sees does not start.
- **He sails with it.** When the boat leaves, his body leaves the cove on every peer. He still stands on the first reef by his traps (he may stand on two islands a run now), and he remembers the trip (`la-esperanza`'s run flag). His memory lines are reworded so they fit a ride from the sandbar or from the cove.
- **He talks about the boat at the boat.** A new NPC role answers a skipper who stands beside the boat he carries on this island, from dialogue states named after the route: a greeting the first time a player talks to him there, a line when the talker holds what the route asks, and rotating chat otherwise. It keeps its own record of who met him there, so his first talk on the reef still plays his greeting and the trap favour.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `escape-routes`: ADDED "Ramón's cove on the coast cay" and "A named skipper's boat takes one boatload".
- `npcs-dialogue`: ADDED "A skipper talks at his moored boat".

## Impact

- Data: the route `esperanza_ii.tres`; `coast_cay.tres` (one row, one route start); `ramon.tres` (a rule beside the boat on island 2, at most 2 islands a run), with `NpcSpawnRuleData.layout_ids` so a rule can name a handmade island; `ramon_talk.tres` (states `esperanza_ii_greet`, `esperanza_ii_ready`, `esperanza_ii_chat`, and the two memory lines reworded); the prompt words in `hud_text.tres`.
- Code:
  - `IslandLayout` reads the start of a rolled route, with or without a POI;
  - `IslandRoutes` marks a named carrier's sighting gone when it sails, tells joiners, and a gone carrier starts nothing;
  - the new `CarrierTalkKeeper` role (one host-to-peer RPC, `sailed`) under the `NpcKeeper`.
- Tests: `test_la_caleta.gd` (data, the roll, the start, the seats, one boatload, the role's lines), `test_la_caleta_solo.gd` (1 player, offline, through the shell: pay, ride, and Ramón on the reef), `test_la_caleta_net.gd` (a client's player pays and rides with the host; the boat and Ramón leave the client's cove; a joiner after the sailing sees no boat).
- Solo: one player pays and rides alone; nothing needs a teammate.

## Out of scope

- His other quests (*Las nasas* in full, *La foto*) and an ending that names him.
- The boat drawn with its name on the bow (it uses the fishing boat's art).
