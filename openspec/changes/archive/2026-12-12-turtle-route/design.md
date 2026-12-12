# Design: turtle-route

## Shape

A tended carrier off the beach. Depends on the `dolphins` change for the SIGHTING starter, `RouteSighting` and its placement (`IslandRoutes.place_sightings`). Everything that decides is data on the route (`turtle.tres`: the care fields, capacity FIXED 2, the dump triggers) plus one tool-verb row; the code adds the care stages to `RouteSighting`, the care's sync to `IslandRoutes`, and one start check.

## Decisions (each with its reason)

1. **A SIGHTING carrier, not a POI.** Decided: Vieja is a `RouteSighting` with no clock window, because `StarterKind.POI` needs the generator's starter-POI forcing (`ChainRouteEntryData.starter_poi_id`), which is not built, and the sighting already gives the same node at the same path on every peer, on the water beside the beach. The ghost net as a reef POI with its own 70% chance waits for that forcing.
2. **Care is data on the route** (`free_hold_s`, `free_tool_kind`, `feed_item_id`, `feed_count`). Decided: fields on `RouteData` rather than a turtle script, because CLAUDE.md asks for data, not code, and the same stages fit any carrier that must be won over first (a later fisherman who wants a payment is the same shape).
3. **Freeing: 8 s by hand, 3 s with a blade.** Decided: a tool-verb row (target `net`, CUT_NET, ×0.375, wear 1), because the "tool in hand" rule already does exactly "needs a knife or a few seconds more without one", shows its own prompt ("Cortarle la red a la Vieja") and wears the blade. 8 s is long enough to matter when a patrol or a shark is near, short enough for a solo player with no knife.
4. **Feeding: three raw fish, one per use, from the user's own hands, any player.** Decided: `fish_raw` only, because a raw fish is what the reef gives (picúas and morays drop it) and a cooked one is the player's own best food; any player can feed, so a party pools fish by feeding in turn, and a solo player feeds all three. Only a player holding a fish is offered the feeding, so the prompt never promises what it cannot do.
5. **She dives if frightened: a shark or a squall dumps the riders.** Decided: `dump_triggers` SHARK_ATTACK and SQUALL, because the crossing already reads both, every beat is warned, and a rider answers it alone (hold on: tie down to the shell before it lands, or climb back after). Rejected: resetting the feeding when a patrol or a noise comes near before launch, because it needs a new noise listener on the sighting and punishes a solo player for something they may not see coming.
6. **Two seats, within 3 tiles.** `capacity_mode` FIXED, `capacity` 2, `board_radius_tiles` 3: the sender and the nearest one other (`RouteLauncher.riders`). "Within a few tiles" of a turtle in the shallows.
7. **The care is the host's, sent through `IslandRoutes`.** `share_care` sets it on the host and sends `receive_care` (authority, reliable) to every client; `send_progress` sends it to a joiner after the departures. Decided: the RPC lives on `IslandRoutes`, not the sighting, because the routes node exists at `Routes` on every peer before any sighting does (CLAUDE.md gotcha: RPCs to child nodes that may not exist on clients yet).
8. **Gone after one trip.** When a tended carrier's route starts, `_depart` marks it gone on every peer, so a second pair cannot ride her: the two-seat limit is per island, which is what makes a party of four split.
9. **Found by sight.** A SIGHTING route with no discover conditions is found by a player within `reveal_radius_tiles` (10) of the carrier. She is there at any hour.
10. **The crossing.** Vessel TURTLE, integrity 80 (rocks and debris still hurt her; at 0 she is gone and the riders swim, as any broken vessel), not beached on arrival (she swims off), 70–90 s (a bit slower than a raft), squall damage ×0.5 (she rides under it). `seen_at_launch` false: she is low in the water, like a swimmer. The deck draws as the raft's until there is turtle art.
11. **Rolled on the reef, never guaranteed**, weight 1 beside the swim, the dolphins and the boat; the raft stays guaranteed and first. `route_count` stays (2, 3).
12. **No turtle nest.** Decided: skipped, because no turtle nest exists in content (only bird eggs and crab nests). The rule "taking the eggs means Vieja never follows you" waits for the set-pieces change, where it is a run flag the care check can read.
13. **Party of four.** Two ride; the others stay with every other route on offer, and escape-routes "Split parties" holds the riders on the next shore until the rest arrive or die. Nothing new is needed.

## Reference games

`reference/` is cloned (`./tools/clone_references.sh`). Ideas and structure only; nothing copied.

- **Brogue CE**, `src/brogue/Movement.c`, `freeCaptive` / `becomeAllyWith`: a shackled captive the player frees by spending turns beside it, who then becomes an ally. Borrowed: the carrier is first a captive you free by staying with it. Rejected: Brogue's captive asks to be freed by talking and becomes a permanent follower; ours is freed by a timed hold and only carries you once.
- **Shattered Pixel Dungeon**, `actors/mobs/npcs/Imp.java`, `Imp.interact` and `Imp.Quest`: a fetch quest that counts tokens the player hands in before the reward. Borrowed: a fixed count handed in at the giver (three fish). Rejected: SPD's single hand-in of the whole count; ours takes one per use, from any player, so a party can pool.
- **DCSS**, `crawl-ref/source/mon-behv.cc`, `behaviour_event` with `ME_SCARE`: a scared ally flees instead of helping. Borrowed: fear makes the helper drop you, here as the existing dump. Rejected: DCSS fear as a status with a duration; ours is one moment per warned beat.
- **Don't Starve Together**, wiki pages *Beefalo* (domestication by feeding, a ridden beast that bucks its rider off) and *Ocean/DST*. Borrowed: an animal won over by feeding, which can throw its rider. Rejected: DST's domestication meters, its numbers and anything about its sea creatures.

## Risks

- Fish: a solo player must kill three picúas or morays (or carry fish from earlier); on a reef without them the route is slow. The raft is still guaranteed.
- Two seats and a party of four: the two who stay need the raft or another rolled route; that is the design's intent ("a 4-player party often has to split routes").
