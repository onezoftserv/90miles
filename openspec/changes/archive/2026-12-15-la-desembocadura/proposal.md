# Proposal: la-desembocadura

## Why

`docs/ISLANDS.md` "Chain variants" gives the mangrove key a second variant, *the river mouth*: a brackish river with bull sharks, the hardwood hammock upstream and a half-sunk ferry. `el-manglar` built the maze and left the river mouth for later (its Non-Goals), the croc thread finished without the bull shark (`docs/BESTIARY.md` row 16), and `TASKS.md` now marks both as this thread's (claimed in PR #277). The bull shark's targeting is already written in `creatures-ai` "Shark targeting" (it strikes a lone swimmer, a companion breaks "alone", a noise sends it off for 20 s), but no shark strikes on ALONE, no creature answers a noise that way, and no painter draws a river. `la-boya`'s `generation_overrides` let a variant change its painter, so the river mouth can be built as a variant of the mangrove chain.

## What Changes

- **The river mouth** (`rio`, weight 0.5 against the standard's 1.0: about one mangrove key in three). The island is named "La desembocadura". Its painter is set by the variant's overrides (layout rule `RIVER_MOUTH`); everything else is the mangrove chain's: its size, its roots, its spit and beach, its POIs, routes, pick-ups and creatures. On landing each player says "Agua carmelita... Ahí sale un río. En esa agua nadie se mete solo." once.
- **The river painter.** The mangrove's land, spit, beach, roots and hammock are painted as on the maze. Instead of two or three wading channels to shallow ponds, one river of brackish water winds in from a mouth on the mangrove coast toward the hammock and stops 3 cells short of it ("upstream"); it is 2 to 5 cells wide, wider at the mouth, and its width and line drift as it goes. What the river leaves of the island's water budget becomes backwaters off its banks, never at the coast. Brackish water is swum, not waded, so the river never cuts the island in two: every place is still reached on foot round the river's head.
- **The passenger launch** (`lancha_de_pasaje`, the variant's signature POI in place of the eco-tour boat): a coastal passenger launch run aground stern first on a mud bank at the river's edge, its bow in the brown water. It holds 3 life vests, 2 inner tubes (its fenders), 2 rope, a tarp and 2 driftwood (its benches).
- **Brackish water's edge.** A POI placed `LAGOON_EDGE` anchors on land beside brackish water (the launch). A POI placed `CHANNEL` may also take brackish water for its inner water (the skiff goes beside the river), and the skiff's carrier floats on it. The oysters stay on the coast's roots beside the shallows.
- **The bull shark** (`tiburon_toro`, BESTIARY row 16), as data on the reef shark's brain. Two lie in the river within 12 tiles of the launch (a posts row appended last, so no other island's creatures move). It patrols the river's water within 14 tiles of where it was posted, comes right up to the bank (no shore margin), investigates a swimmer within 8 tiles, circles them for 4 to 7 s with its fin rising in the last second, then strikes for 30 damage and bleeding if the swimmer is bleeding, tired (energy under 20) or **alone** (no other player and no living companion within 5 tiles). A swimmer who climbs out onto land is out of reach. Any noise that reaches it (a conch horn, a fight, a swing close by) sends it off for 20 s, solo too. A spear hit in its tell sends it off as the reef shark's nose does. 70 health, speed 4.
- **The reef shark's brain learns two data switches** for this: the ALONE strike condition (`CreatureData.alone_radius_tiles`, already in the data) and a noise counter (`Trigger.NOISE` → `FLEE`, already in the counter enums, now read by `PatrolCircleStrike`). A creature with a home range (`prowl_tiles`) picks its patrol goals round its post. Creature water navigation counts brackish water as water. The reef shark's data names none of these, so it behaves as before.
- **Seen and drawn.** The album line, codex text, libreta note, a sheet recoloured from the reef shark (a stockier grey-brown shark with a blunt snout) and a hand-drawn launch half sunk on the bank.
- **The run bot** keeps out of a river a bull shark has been seen in (it never swims brackish water anyway: it walks round the head), and when a bull shark circles it in other water it heads for the nearest land.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "The river painter", "The river mouth" and "Brackish water's edge".
- `creatures-ai`: ADDED "Bull shark in the river"; MODIFIED "Creature navigation" (brackish water is water for creatures that swim).

## Impact

- Data: `chains/mangrove_maze.tres` (its variant `rio` with `generation_overrides` {layout_rule: RIVER_MOUTH}), `pois/lancha_de_pasaje.tres`, `creatures/tiburon_toro.tres`, a bull shark row at the end of `creature_posts.tres`, its note in `apuntes.tres`, its art and the launch's decor look.
- Code: `RiverMouthPainter` (new, layout rule `RIVER_MOUTH`, sharing the maze painter's land, spit, patch field and hammock steps), `IslandGenerator`'s painter table, `PoiPlacer` (`LAGOON_EDGE`; brackish for `CHANNEL`), the starter carrier's water, `CreatureNav` (brackish water in the water grids), `PatrolCircleStrike` (ALONE, the noise counter, the home range), `CreatureWorld` (the company round a swimmer).
- Run bot: the river rule and the circle escape; `RUNBOT` line counts bull shark circles and strikes.
- Tests: `test_la_desembocadura.gd` (the draw, the painter over 200 seeds, the hash of a standard mangrove, the launch, the posts, the brain's ALONE, company, noise and home range, the reef shark unchanged), `test_la_desembocadura_solo.gd` (1 player, offline, through the shell on a real river seed), `test_la_desembocadura_net.gd` (host and client).
- Docs: `docs/ISLANDS.md` (the river mouth's "Built as"), `docs/BESTIARY.md` (row 16 as built), `TASKS.md`, `docs/CONTENT_MANIFEST.md`.
- No new autoload. Solo: a lone player is the bull shark's natural prey, and has four answers that need no teammate: stay out of the river (walk round its head), get out before the circle ends, a noise (the conch horn), or a companion within 5 tiles.
