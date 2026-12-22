## Why

The owner asked for a full pass over the art, "even the pixel art decisions and sizes". The places of the islands were toys: an almendrón 32 px long beside a person of 28, a hotel pool one could step over, a billboard as low as a bed, a cave smaller than its radio. A player walked past them without knowing what they were.

## What Changes

- **Twenty-nine pictures drawn again**, each as big as it is beside a person: the almendrón, the bus stop, the billboard, the antenna, the dead light, the pole of names, the generator, the comité's porch, both wells, the pool, the quarry, the rock pools, the bird colony, the radio's cave, the turtle's and the crabs' nests, the crab mounds, the hideout, the ghost net, the wedding's arch, table and radio, the queue's list, the Ánimo places, the drowned man, the tide pool, the cave's chamber and the cut trail.
- **The almendrón is three cars, not one worn backwards.** Beached, it has no tyres and no paint. Bailed, its drums are tied on. Mended, it has a deck of sticks and a propeller.
- **The pool and the quarry's pit lie in the ground**, so whoever walks round them is never under them, and no bush grows in the water.
- **What lies in the ground has no line round it.** The pool, the quarry's pit, the rock pools and the turtle's nest are ground: they end where they begin, as the sand and the mud do, and their pictures are with the ground's.
- **What lies behind a tall picture shows through it**: signs, chests and heavy finds too, as people and pick-ups already did, through a hole cut on the pixel grid with a closed edge, as small as the find.
- **A painter without packs**, `tools/art/monte.py`. `structures.py` and `creatures.py` can build named sheets alone, and `terrain.py` named copies.

## Impact

- Specs: `art-pass`.
- Code: `well.gd`, `PoiData.fitting_flat` and `growth_rule.gd`, `turtle_nest.gd`, `crossing_deck.gd`, `see_through.gd` and its shader (which the trees share), `decor_view.gd`, `route_sighting_look.gd`; tools `monte.py`, `structures.py`, `creatures.py`, `terrain.py`.
- Looks only: no cell, reach, hold, seat, deck or loot moves.
