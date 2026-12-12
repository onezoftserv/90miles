# Proposal: turtle-route

## Why

Three of the ten escape routes in `docs/GAME_DESIGN.md` §7 are built beyond the raft and the swim: the dolphins and the fishing boat (`dolphins`, `fishing-boat`, PR #164). "Ride the turtle" is the reef's own route (`docs/ISLANDS.md`, reef POIs: "The ghost net: Vieja the turtle, tangled"; escape routes: "Turtle (quest)") and the only one with a two-seat limit, which the design keeps on purpose: "a 4-player party often has to split routes and meet on the next island". `DataEnums.Vessel.TURTLE` already exists.

## What Changes

- **Carrier care** (new `RouteData` fields, group "Carrier care"): `free_hold_s`, `free_tool_kind`, `feed_item_id`, `feed_count`, and `RouteData.needs_care()`. A SIGHTING carrier that needs care is first freed (a hold), then fed one item a use, and only then ridden. Data, so a later tended carrier needs no script.
- **`RouteSighting` stages** FREE, FEED, RIDE, GONE: the hold, the prompt and the tool kind follow the stage on every peer; the host's use frees, feeds (one item from the user's hands) or asks `IslandRoutes.start_for`. Only a player with the item is offered the feeding. Placeholder drawing: a shell in a net (client-side only).
- **`IslandRoutes` carries the care**: `share_care` (host) and `receive_care` (an RPC on the node every peer has), the care sent to a joiner after `receive_progress`, `carrier_ready` refusing a start until the carrier is freed and fed, and a tended carrier marked gone on every peer when its riders leave. A SIGHTING route with no discover conditions is found by being within its reveal radius of the carrier.
- **A blade cuts the net**: a `tool_verbs.tres` row (target `net`, CUT_NET, ×0.375, wear 1, prompt `cut_net`): 8 s by hand, 3 s with the knife or the grandfather's knife in hand.
- **Route `turtle`** (`game/resources/routes/turtle.tres`): SIGHTING carrier `vieja` on the water beside the beach nearest the raft site, no clock or weather window, found within 10 tiles; freed in 8 s, fed 3 raw fish; capacity FIXED 2 within 3 tiles; vessel TURTLE, integrity 80, not beached on arrival, 70–90 s, squall damage ×0.5; **she dives if frightened**: `dump_triggers` SHARK_ATTACK and SQUALL throw riders who are not holding on (tied) into the water.
- **The reef chain rolls it**: a `turtle` row in `reef_traps.tres` (weight 1, not guaranteed, with a hint). The raft stays guaranteed and first.
- **Words**: `route_turtle`, `free_turtle`, `cut_net`, `feed_turtle` in `hud_text.tres`; vessel words `climb_aboard.turtle`, `tie_down.turtle`, `untie.turtle` ("a la tortuga", "al carapacho"); "Tortuga" on the crossing strip (`crossing_text.tres`).

## Solo

Exactly one player, offline, frees her (a lone hold, no teammate), feeds her three fish caught alone (picúas and morays on the reef drop raw fish), and rides her alone: one rider fills a two-seat carrier. `test_turtle_route_solo.gd` finds, frees, feeds, rides and lands on the next island with one offline player through the real shell.

## Party of four

Two ride (the sender and the nearest rider within 3 tiles, `RouteLauncher.riders` FIXED); the others keep the island and every other route on offer, and escape-routes "Split parties" already holds the riders on the next island's shore until the rest arrive by another route or die. `test_turtle_route_net.gd` covers three players: two leave and the third stays, and Vieja is gone for everyone.

## Out of scope

- The turtle nest set piece ("taking the eggs means Vieja never follows you"): no turtle nest exists in content (`grep nest|huevo` finds only bird eggs and crab nests). It waits for the set-pieces change.
- Vieja as an NPC or party member (`npc_data.gd`'s `vieja_turtle` companion block), the ghost net as a POI with its 70% chance, and real turtle art at the sighting and on the crossing (the deck draws as the raft's).
