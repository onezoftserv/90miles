# Proposal: fishing-boat

## Why

Only the raft and binoculars-and-swim were built of the ten escape routes (adversarial review). "Signal a fishing boat" (`docs/GAME_DESIGN.md` §7: fire or mirror at the right hour; the boat may not stop; patrol may see the fire) adds a route with a different risk from the other two: not the sea but the shore. It reuses the fire, the patrol's smoke watch, the launch sight and the crossing; the only new rule is the carrier's chance.

## What Changes

- **Route `fishing_boat`** (`game/resources/routes/fishing_boat.tres`): a SIGHTING route (the starter kind the `dolphins` change adds). The boat's lamp shows off the beach in the first hour of the night (20:00–21:00) and the last before dawn (05:00–06:00), the hours the escape-routes spec already gives ("Weather gating"). The player who hails it needs a lit fire within 3 tiles. It takes everyone within 6 tiles of the boat (capacity all).
- **The boat may not stop** (`success_chance` 0.6, now read by the host for any route below 1). The roll is one seeded draw per run seed, route and in-game hour, and a boat that did not stop is not asked again that hour. A refusal spends nothing and emits `IslandRoutes.carrier_passed`.
- **The patrol may see the fire**, through what already exists: the signal fire is a real lit fire, so the patrol's smoke watch sees it as any fire, and the route is `seen_at_launch`, so a hail inside a lit searchlight cone is a spot and does not start (island-pressure's rule). `patrol_alert_chance` stays 0: no dice on top of a real sighting.
- **The crossing**: vessel BOAT, integrity 200, not beached on arrival (borrowed), 60–75 s, shark chance ×0.5, squall damage ×0.5, no dump triggers. Words: "Barco" on the crossing strip, "al barco" / "del barco" in the tie-down prompts, `route_fishing_boat` ("Hacerle señas al barco de pesca").
- **The reef chain rolls it**: a `fishing_boat` row in `reef_traps.tres` (weight 1, not guaranteed).

## Solo

With exactly one player, offline: a lone player lights a fire by the boat's spot (a fogata from the fire-anywhere recipe needs no teammate), hails it, and if it stops rides it alone; if it does not, they wait for the next hour the boat passes. `test_fishing_boat_route_solo.gd` finds, starts and lands on the next island with one offline player.

## Out of scope

- The mirror. The spec's hours are night, and the mirror signals by day ("Pa' hacer señas a los barcos de día"); see design.md D3.
- Ramón as the sandbar's carrier (`docs/ISLANDS.md`), the chain row's `chance` field, and the boat's own sprite at sea (the crossing deck draws as the raft's).
