# Proposal: dolphins

## Why

An adversarial review found that only 2 of the 10 escape routes in `docs/GAME_DESIGN.md` §7 are built (the raft and binoculars-and-swim), so every reef rolls the same way out. "Follow the dolphins" is the cheapest honest third route: low risk, timing only, everyone who can swim. `DataEnums.Vessel.DOLPHIN_POD` already exists, and the crossing already runs swimmers (binoculars-and-swim).

## What Changes

- **A new starter kind, `RouteData.StarterKind.SIGHTING`**: a carrier seen just off the beach. `IslandRoutes.place_sightings` puts one `RouteSighting` (an `Interactable`) per offered SIGHTING route on the water cell touching land nearest the raft site, at the same path and cell on every peer. It shows, and can be used, only while the route's clock and weather requirements hold on the shared clock; the host's use asks `IslandRoutes.start_for`, as the raft does. Its look is a rough placeholder drawn in code (three fins).
- **Clock conditions**: `ConditionCheck` now reads `DAY_PHASE_IS` and `TIME_IN_PHASE` from the player's climate (`ConditionCheck.clock_holds`); they were data-only and always false.
- **Route `dolphins`** (`game/resources/routes/dolphins.tres`): needs dawn and clear weather; capacity per swimmer, each rider at 75 energy or more; riders gather within 6 tiles of the pod; riders swim with a 0.2 drain factor and no shark (`shark_multiplier` 0); found by a player within 12 tiles of the pod at dawn in clear weather (a SIGHTING route is discovered only within `reveal_radius_tiles` of it while it shows). Missing dawn means waiting a day.
- **Discovery is checked every second on the host** (as well as on weather changes and spawns), so a route whose discovery follows the clock is found when its window opens.
- **The reef chain rolls it**: a `dolphins` row in `reef_traps.tres` (weight 1, not guaranteed). The raft stays guaranteed and first.
- Prompt words `route_dolphins` in `hud_text.tres` ("Seguir a los delfines").

## Solo

The route works with exactly one player, offline: one swimmer at 75 energy is a full party, the pod needs no teammate, and a lone player finds it and follows it at dawn. `test_dolphins_route_solo.gd` finds, starts and lands on the next island with one offline player.

## Out of scope

- The Músico drawing the pod closer, the pod driving off El Tigre, and real dolphin art (a placeholder is drawn).
- The handmade islands' route lists (sandbar, coast cay, cayo sin norte) are unchanged; the mangrove chain that `docs/ISLANDS.md` gives the dolphins does not exist yet.
