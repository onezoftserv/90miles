# Design: la-caleta

## Context

- `la-esperanza` (queued) lets a drawn island roll routes: `IslandLayoutData.route_rows`, rolled once per island hash by `PoiPlacer.carrier_here` (`IslandRoutes.offered_ids`). The island as drawn (run seed 0, test copies) offers its `route_ids` alone. A row's `starter_npc_id` names the carrier (`IslandRoutes.carriers`), and a named carrier who takes riders sets the run flag `rode_with_<npc>`; Ramón's first talk on the first reef then opens with the trip (a `greet` variant).
- A SIGHTING route's carrier is put on the shore water nearest its route start (`place_sightings`' `starts`, from `IslandLayout.route_starts`), else nearest the raft site. A drawn start must name a route in `route_ids` and a POI, which stands as decor (`IslandLayout._read_starts`).
- `RouteData.CapacityMode.FIXED` takes the sender and the `capacity - 1` nearest within the boarding radius (`RouteLauncher.riders`). A HAS_ITEM requirement marked `consume` is taken from the starter at the start (`RouteLauncher.spend`).
- An NPC rule with a `route_id` stands the NPC beside that route's sighting when the island offers it (Papo by the launch). `NpcData.max_per_run` caps the islands an NPC stands on (Ramón: 1, the first reef).
- `NpcTalk` keeps one "met" per player per run and one favour per NPC (the first quest). The people roles (`NpcRole`: the boatman, the informer…) may answer a talk in place of it.
- The coast cay (`coast_cay.tres`, 112x76 cells drawn) has a shallow bay inside its C. Its north-east corner sits under the rocky point, 61 steps from the landing; the watch post on the point holds the cay's 4 nails, 20 steps from that corner.

## Goals / Non-goals

- Goals: the coast cay's "Ramón's cove" from docs/ISLANDS.md with *El trato* from docs/CHARACTERS.md, as data on the existing route, NPC and talk machinery; the same on every peer with nothing new sent except his leaving; solo first.
- Non-goals: *Las nasas* in full, *La foto*, Ramón in the endings; new boat art.

## Decisions

### D1. A rolled row on the coast cay
`coast_cay.tres` gets one `route_rows` entry: `esperanza_ii`, chance 0.4 (docs/ISLANDS.md's 40%), `starter_npc_id` `ramon`, with a hint. It rolls like the sandbar's boat: once per island hash, the same on every peer, never on the island as drawn. The raft stays guaranteed.

### D2. The mooring is a route start with no POI
The layout's `route_starts` holds `esperanza_ii` at (57, 28), the sand at the bay's north-east corner under the rocky point. The boat moors on the shore water nearest it, (56, 28), and Ramón stands on the sand beside her, (56, 27). `_read_starts` now accepts the start of a route the island may roll (`route_rows`), and such a start may name no POI: it anchors the carrier and stands no decor. A start of a route in `route_ids` still needs its POI, so the existing checks keep their meaning.
- **Why no POI.** docs/ISLANDS.md's cove is "Ramón and *La Esperanza II*": on a run without them there is nothing to see, and a lone decor would promise a boat that never comes.
- **Why the bay.** It is sheltered from the open sea, so the patrol's light rarely reaches a launch there; it is a walk from the landing (61 steps, the raft site is 12) and close to the watch post's nails (20 steps), so paying him is a trip, not a detour.

### D3. El trato: three nails, taken at the start
The route's one requirement is HAS_ITEM `nails` ×3, `consume`, from the starter. The route card, the hint and Ramón's lines say so. Nails are also what mends a raft and what the reefs' launch takes, so the price is a real choice. No quest record is needed: the deal is closed by boarding, so a player who carries the nails decides when.
- Rejected: a favour quest that opens the route. `NpcTalk` holds one favour per NPC (his trap favour on the reef), and a second would need per-place favours for one deal that a requirement already expresses.

### D4. Four seats, he counts himself
`capacity_mode` FIXED, `capacity` 3: the player who boards and the two nearest within 6 tiles. A full party of four leaves one behind, who takes the raft or another route. Solo and pairs always fit. The companions' boarding rule ("if there is room after the players") already reads the same capacity.

### D5. A named skipper's boat takes one boatload
In `IslandRoutes._depart`, on every peer, the sighting of a route with a named carrier (`carriers`) is marked gone with its riders, as a tended carrier is. A joiner is told (the care message, now sent for named carriers too), and `carrier_ready` refuses a gone carrier, so no path starts it again. Without this the fourth player could ride the same boat a minute later, and the seat count would mean nothing.
- It applies to Ramón's boat off the sandbar too: once it took riders it does not come back that night. That is the same man and boat, and the same rule.

### D6. He stands by the boat, and leaves with it
`ramon.tres` gets a second rule: the handmade island `coast_cay`, island 2, `route_id` `esperanza_ii` (stand beside the boat). A rule's `chain_ids` name chains only (the content check holds them to `chains/`), so `NpcSpawnRuleData` gets `layout_ids`, handmade island ids checked against `islands/`; a rule holds on an island either list names (`NpcPlacement.rule_for`), and with both empty on any island, as before. `max_per_run` becomes 2, so the cove does not use up the first reef. When the boat sails, the new role marks him gone from that island on the host (a later load does not stand him again) and tells every peer to take his body away (`sailed`). On the first reef he stands by his traps as before, and since he carried riders, his first talk there opens with the trip.
- His two memory lines are reworded so they fit both trips: "Los del banco" and "El viaje no te lo cobro" go, "De lo del viaje, ni una palabra" comes in.

### D7. A skipper talks at his boat (a role, its own "met")
`CarrierTalkKeeper` (an `NpcRole`, node `Carrier`) answers a talk to an NPC who stands, by a rule with a `route_id`, beside the carrier of that route on this island, when the island's row names him as its carrier. It plays the NPC's dialogue states named after the route:
- `<route>_greet` on a player's first talk with him on this island;
- `<route>_ready` when the talker meets the route's requirements (`RouteLauncher.can_start`);
- `<route>_chat` otherwise, rotating.
It keeps its own record of who met him there, and reports a first talk as a first meeting (the libreta's line). `NpcTalk`'s record is left alone, so on the first reef his first talk still plays his greeting (or its memory variant) and offers the trap favour. On the reef or the sandbar the role never answers: his rule there names no route, or he does not stand.
- Rejected: greeting variants keyed on the chain. `NpcTalk`'s single "met" would make his reef meeting a later talk, skipping the trap favour's offer.

### D8. The crossing is his fishing boat's, and he sails at night
Boat, integrity 200, not kept on arrival (he keeps his boat), 60–75 s, shark chance and squall damage ×0.5 as `fishing_boat`, no hour window, no fire and no refusal chance (he is moored and expecting you), `seen_at_launch`. It is drawn with the fishing boat's art (SightingArt's boat for a boat vessel) and its masthead lamp.
- **A launch the patrol sees does not start**, as the raft's: by dawn, day and dusk the guard watches the whole sea (`LaunchSight`), so in practice he sails at night, out of the searchlight. His greeting says so ("Y se sale de noche, una vez na' más"), and with the nails in hand his ready line has a variant for any phase but the night ("espera que oscurezca"), gated by a negated `DAY_PHASE_IS` NIGHT (`NpcTalk` already picks a state's variants).
  - Rejected: a night requirement on the route. A clock requirement is a window, and a window hides the sighting outside it (`RouteSighting.showing`): the boat would vanish from the cove by day while Ramón stands beside the water.
  - Rejected: no `seen_at_launch` ("the patrol knows his boat"). Every other launch from an island waits for the dark; a boat that leaves at noon would make the coast cay's night pointless for the party that pays.
- **The cutter outside.** The crossing that leaves the coast cay closes act 1, and `CutterPass` reads the act, not the vessel: La Esperanza II meets the cutter's sweep like the raft. A boat has a deck, a lashing point and paddles (`Crossing.setup` for any shared vessel), so riders lie flat or paddle for the dark side as on the raft.

### D9. The carrier's prompt warns of a seen launch
The raft's prompt adds the launch warning while a patrol would see its launch (inventory-hud "Launch warning": "De día te ve la lancha." / "Sal de noche o con turbonada.", "La luz te 'tá alumbrando."). A carrier's prompt said nothing, so a player could board a moored boat at noon and be spotted with no word. `InteractPrompt.route_launch_lines(route, …)` gives the same lines for any route seen at launch, and a carrier ready to ride adds them before the companions' line: Ramón's boat, and with it the fishing boat and the wreck's launch, the two other carriers seen at launch. It never refuses; the host decides.

## Reference games

- **DCSS:** `shopping.cc` (`ShopMenu`, `shop_item_price`) sells at a fixed, stated price paid at the counter, the same however the player got there.
  - Borrowed: the deal is one stated price, paid at the moment of the service, with no haggling and no reputation.
  - Rejected: gold. A price in a scarce material the island also needs (nails) makes the payment a choice about the raft.
- **Shattered Pixel Dungeon:** `Wandmaker` (actors/mobs/npcs/Wandmaker.java) asks for one item fetched on its level and pays with a service.
  - Borrowed: an NPC on one level whose ask is one concrete thing found on that level.
  - Rejected: the quest record and the reward choice; boarding closes the deal.
- **Brogue CE:** allies follow the player down the stairs only when adjacent (`playerMoves`/`startLevel` in src/brogue/Time.c and Movement.c), so who comes along depends on who is close when you go.
  - Borrowed: the seats go to the riders nearest the boat when it leaves.
- **DST:** wiki pages *Boat* and *Crabby Hermit*: a boat's capacity is its deck, and an island NPC trades favours for services.
  - Borrowed: a boat that holds only so many, and an island character whose help is paid for in materials. No names, text or numbers from DST.

## Risks / Trade-offs

- A party of four splits: the one left behind crosses alone on the raft. That is the design ("someone stays or finds another way"); the run bot never takes this route.
- The coast cay's careful solo numbers move only on runs where a player pays; the bot does not, so its measures are unchanged, except that Ramón and his boat now stand in the bay on four runs in ten.
- If Ramón cannot stand (no free cell), the boat still takes riders: the deal is the boat's requirement, not his talk.
- The ready state's rotation is one count per player for the state, its variants included (`NpcTalk`), so the night line a player hears after the day one is the second.
- `test_run_bot` (seed 39) and the bot's measures: the bot never talks to NPCs or takes other routes; on runs whose coast cay rolls the cove it walks past a boat and a man it never uses.
