> v2. Not to be built before 1.5 is out (`docs/v2/new-content.md`, part 4, second half). After `el-amarillo` (the small print) and `hay-puesto` (whoever waits at the arrow and the man who knows), and after `y-la-balsa`, whose deck it asks. Written on 2026-12-23 against main at `e4d0c7bf`; check the file names again before starting.

## Why

The small print of El amarillo has six prices, and three of them are all that island 2 ever sees. By the fifth run you know the paper by heart. The sea already has a current, a fog and a squall that nobody chooses, and the islands already have a plane that drops food and a guard that walks away from its dinghy, on one stay in five or in ten. This puts all five on the paper, where one can take them or leave them. And two of them are the first print that talks about the island and not about the way there.

## What Changes

- **Five more prints, eleven in all.** Leaving island 2 the paper has one of six; leaving 3 and 4, one of ten. A run shows six headings, so it takes a good many to read them all.
- **With the current** (out of island 2): a quarter less sea, and the water pushes the raft to one side from the first second to the last. Over there the waves are breaking. You paddle a little all the time, or you go over to the other side first and then have your hands free for a while.
- **Through the fog** (out of 3 and 4): no swell, no squall, no shark unless a fish's blood brings it, and no cutter that can find you. Rocks and driftwood come into view at five tiles (four with company), where ordinary fog shows eight and a clear day eleven. But you hear each rock before you see it, and from which side; and with friends, whoever stands at the bow has a job at last.
- **With a squall** (out of 3 and 4): it comes for sure, forty seconds out. And whoever is still aboard when it blows over has three cups of rain to take along.
- **And there, the plane:** the patrol plane that drops water and rations on whoever it sees, for sure and by day, with the American cutter that comes after it.
- **And company's coming:** somebody else's fire on the far point, the guard that comes to look at it, and their dinghy unattended on the shore with the oars in it.
- **The man in yellow** has a word on each and one more for whoever came that way, and from the second talk on island 2 he gives his word there too.
- **Solo:** each was measured or thought out for one pair of hands first; the fog is a little closer for a crew than for one alone. **With friends**, the current keeps one busy and leaves the rest free, the fog wants a lookout, the squall gives water to each.

Two of the plan's ideas are out. *Only by night* cost nothing to whoever leaves at night anyway and five minutes of thirst to everybody else; its quiet sea went to the fog. *An island with rope and no water* meant making another island, and the thirsty would have paid for it. The plane is what came in its place.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `journey`: ADDED "What a heading says of the island"; MODIFIED "The small print of a heading" (of `el-amarillo`: eleven, where each is dealt, how often).
- `crossing`: ADDED "The sea that slides", "Through the fog", "With a squall"; MODIFIED "The price of a heading" and "What was read is what comes" (of `el-amarillo`), "Paddling" (as `tres-luces` left it), "What lies on the course is called", "The lookout's earlier warnings".
- `npcs-dialogue`: MODIFIED "The man at the arrow" (as `hay-puesto` left it: what he says of an island's print, and his word on island 2 from the second talk).
- `libreta`: MODIFIED "The heading in the libreta" (of `el-amarillo`: the two that are written when it happens).
- `weather-daynight`: MODIFIED "Fog on screen" (the closer round at sea).
- `audio`: MODIFIED "What to dodge is heard coming" (of `lo-que-trae-la-mar`: every rock, by this heading in the fog).
- `coop-networking`: ADDED "The later prints on every peer".
- `art-pass`: ADDED "The breakers".

## Impact

- Changed: `scripts/run/rumbo_deck.gd`, `scripts/crossing/sea_price.gd` and five more files in `resources/precios/`, `scripts/crossing/price_pass.gd`, `scripts/levels/set_piece_sites.gd` and the three that ask it (`avioneta_keeper.gd`, `humareda.gd`, `chalupa.gd`), `lo_que_trae.gd`; `scenes/crossing/crossing.gd` (launch, the end of a blow), `scripts/crossing/crossing_steer.gd`, `crossing_course.gd`, `crossing_tuning.gd` and its `.tres`, `scenes/crossing/crossing_hud.gd`, `scenes/crossing/crossing_hazards.gd` (the lookout's marks over the fog), `scripts/audio/sea_signs.gd`, `scenes/art/weather/fog_overlay.gd`, `scripts/world/weather_cycle.gd`; `amarillo_keeper.gd`, `libreta_keeper.gd`; `resources/crossing_text.tres` and the man's texts; `tests/hooks/pre_run.gd`, `tests/helpers/run_bot.gd`.
- New: the breakers' foam (`scenes/crossing/crossing_breakers_look.gd`), one sheet drawn already, with the rule that lays it and the water it throws at the hull (`docs/v2/art/mas-letra-chiquita.md`). The other four use the pictures the game has. No new island, person, creature or item, and no new message between machines.
- Documents: `docs/GAME_DESIGN.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md`.
- About 2,750 lines in four pull requests: the plane and the company (700), the current (700), the fog (800), the squall (550).
- It deals the paper again: on some headings of some numbers one of the new prints takes the place of an old one. It raises the seed's version ("the series"), and is best released together with another change that does.
