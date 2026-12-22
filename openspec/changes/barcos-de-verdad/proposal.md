## Why

The owner's most visible complaint in the art pass is size: "even the pixel art decisions and sizes". A fishing boat was 48×32, three people wide with no room for one, and the coast guard's cutter was 96×48, hardly longer than its own crew. The docks lay flat on the ground like doormats. A game about leaving by sea has to have boats one could leave in.

## What Changes

- **Every boat and ship redrawn at people's size.** A fishing boat, the family's boat, the 68 boat and the stranded launch have a deck a crew of three stands on; the smugglers' go-fast three big motors' worth of hull; the patrol launch 112 long; the cutters 160×96 with a bridge, a mast and a boat on a davit; a dinghy, a skiff and a rowboat of 56 to 64; a jet ski with a saddle, handlebars and two riders one can tell apart.
- **Docks that run out over the water** on piles, on whichever shore the island gives them, with the boards underfoot as deep as a person is tall, a picture for each side, and their own shadow on the water.
- **The two wrecked passenger boats and the wreck field have a deck.** What lies on their cells lies on their boards; what stands on the deck hides only who is behind it.
- **The plane, its crate and the drone** redrawn to match, with one round shadow that fits their length.
- **Boats lie in the water.** Each is cut at its water line with the ripple on it, sorts by where it floats, and turns see-through round a swimmer behind it. A boat drawn from the beach keeps its whole hull on the water and lies along a dock, not under it. The squad's dinghy is rowed in by two soldiers one can see.
- **Foam, mud and thin rails go without an outline.** They are water and ground, or one pixel of steel. The recipes name them by rows and colours, and the checks let only those through.
- **`tools/art/boats.py`** paints all of it from code, with no pack, the same bytes each run.

## Impact

- Specs: `art-pass`.
- Code: `SightingArt`, `RouteSightingLook`, `GuardacostasArt`, `PatrolLook`, `DinghyLook`, `LanchaLook`, `CrossingCutterLook`, `CrossingFishermanLook`, `CaptureSea`, `AvionetaView`, `DroneView`, `PatrolData` (two art fields); new `BoatAfloat`, `HullShadow`, `Pier`, `DeckedBoat`; tools `boats.py`, `creatures.py --only`, `structures.py --only`, `loose` parts in `rim.py`, `check.py` and the art tests.
- Looks only: no cell, catch, hail, row of hits, light or speed moves.
