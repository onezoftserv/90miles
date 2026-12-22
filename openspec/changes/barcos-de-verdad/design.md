# Design

## Decisions

- **D1 Sizes come from the crew.** A person is 16 px wide and 28 tall. A boat's length is the people it carries side by side, plus a motor and a bow: 96 for a crew of three, 56 to 64 for two at the oars, 112 for the patrol, 160 for a ship. The cabin's door is a person's. The cutter stops at 160 because the view is 640: a longer one would never be seen whole.
- **D2 One hull, many boats.** `boats.py` has one way to draw a hull seen in 3/4 from the south: the deck in planks, the near side, the gunwale round it, the boot stripe at the water. Each boat gives it a shape, a paint and what stands on it, so they look built on the same coast. Rejected: scaling the old pictures up (their pixels would be of two sizes).
- **D3 A boat has a water line, in data.** `SightingArt.water_rows`, `GuardacostasArt.hull_water_row` and the rest name the frame's row the sea comes up to. The picture is placed by that row, cut there by the shader the raft already uses, and sorted by where it floats. Before, each boat had an offset by eye, and a bigger picture would have sunk into the beach.
- **D4 The rules' places do not follow the picture.** The fishing boat is still hailed from the cell it was, the patrol boat's searchlight still starts on its position, the landing is the same cell, the cutter covers the same lanes at the sea's edge (its stern is beyond it) and the smugglers' boat comes to the same spot. The launch's lamp moved from the roof of its cabin to a post amidships, so that the position a player measures the light from is over the middle of the hull. `keeps_off` is drawing: how far out a boat may be drawn from its cell so that its hull lies on water. It now takes the hull, not the whole picture, and the boats that were small enough to lie on their cell take a step too.
- **D5 What hits is what is drawn.** No picture that hits changed its rows: on a crossing the cutter's danger is its beam, on the lanes the beam covers, and its hull never comes over the deck.
- **D6 See-through is for boats too.** A 72 px boat hides a swimmer. `BoatAfloat` puts the water line and `SeeThrough`'s hole in one material, since a sprite has one.
- **D7 A dock finds its water.** The generator puts a dock's cell on the shore and says nothing of the side. `Pier` reads the nearest water within four tiles and runs that way: east or west by mirroring, north or south with a picture of its own. Its land end is flat, underfoot; the rest stands on piles, so a swimmer goes under it. Its cells are still water: a dock to walk on is a change to the island's cells, a rule, and is left open.
- **D8 Two parts for a wreck with things on it.** Whole and upright, the tour boat hid the cooler and the people on its cells. Its sheet now holds the deck, drawn flat, and the awning or cabin, drawn upright from its own foot (`DeckedBoat`).
- **D9 Boats beside a dock.** `shift_for` counts the dock's boards as it counts the sand, after it. A brush of 160 px² counts as a boat alongside. The lighthouse's rowboat lies in front of its dock.
- **D10 The dinghy has rowers.** An empty boat rowing itself in was a joke by accident. Two of the guard's own looks sit in it, cut at the gunwale; ashore they are the squad.
- **D11 The capture scene's sea.** The cutter there lay with her light coming out of her stern, and her water line was never cut, because its row was counted from the wrong corner. She now lies bow to the light's side, cut like the rest.
- **D12 No pack.** `creatures.py` and `structures.py` take `--only <sheet>`, so a sheet painted here is built without the packs the others need.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Boat", "Dock Kit", "Rowboat"; `docs/REFERENCE_DST.md`): borrowed, that a boat is a floor one stands on, as big as the people and the things on it, and that a dock is a piece of land on piles. Rejected for now: docks one builds and walks on (D7).
- **Shattered Pixel Dungeon**: borrowed, that a thing taller than its cell is drawn from its foot and the wall in front goes see-through for the hero behind it; it is the rule D6 gives to boats.
- **Brogue CE**: borrowed, that a bridge changes what is drawn over water and the water stays what it is under it, which is how a pier's cells work here. Rejected: a bridge as a cell of its own.
- **DCSS**: its big monsters are drawn larger than their one cell, and the cell is still where one hits them. Borrowed for the ships (D4).
