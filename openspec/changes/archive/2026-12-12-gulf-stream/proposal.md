# Proposal: gulf-stream

## Why

"Ride the Gulf Stream: compass + charts + navigator skill; fast; easy to overshoot; raft-sized" (`docs/GAME_DESIGN.md` §7, §8: a Maestro, Navigation 2 or a compass with charts cancels drift; the secret *Brújula rota* and *Mapa sin norte* never count) is the last route not built. `compass.tres` and `charts.tres` exist, but the charts are laid nowhere and the compass only in a cave's tide cache; skills grow by use (`la-practica`) but no condition reads them. `tarp-sail` built drift, overshoot and the raft's variants; this change uses them.

## What Changes

- **Route `gulf_stream`** (`game/resources/routes/gulf_stream.tres`, "La corriente del Golfo"): a BUILD_SITE route started by the raft itself (a raft variant, `IslandRoutes.launch_route`), needing the raft built, the sender carrying the compass and the charts, and the sender a navigator: a Maestro or Navegación 2 (`SKILL_AT_LEAST`, built in `tarp-sail`). Found by carrying the charts ("the Stream marked in blue"). Capacity all (the raft's), the raft (beached), 40–50 s (the fastest), current 2 tiles/s, overshoot at 40.
- **The island lays the instruments**: `island_finds` compass 1, charts 1 (`RouteFinds`, built in `wreck-repair`).
- **Easy to overshoot**: the navigator aboard cancels the push (crossing "Riding a current"); a navigator who falls in leaves the raft to the full 2 tiles/s (a quarter while anyone else steers), so 20 s in the water alone carries a solo raft past the island: the raft is lost and the rider lands spent.
- **The reef chain rolls it**: a `gulf_stream` row in `reef_traps.tres` (weight 1, with a hint).

## Solo

One offline player picks up the laid compass and charts, has Navegación 2 by the reef (two or three crossings landed, `la-practica`) or plays the Maestro, launches alone and stays aboard. `test_gulf_stream_route_solo.gd` (7 tests) finds, prepares, starts and lands through the real shell, and lands an overshot rider without the raft; `test_gulf_stream_route_net.gd` checks the hand-over and the drift on a client.

## Out of scope

- Mid and far distance bands (the Stream on every crossing past the coast): still not built; this route carries its own current.
