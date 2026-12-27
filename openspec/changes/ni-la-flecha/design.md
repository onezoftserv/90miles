## Context

`SiteArrow` puts one arrow where the way to the raft leaves the picture. A window, a bubble or a call in that place takes the arrow away until it goes. `TeammatePointers` steps along the edge instead (`clear_place`), and since `ningun-nombre-tapao` it does so for the names over the heads too.

## Reference games

- **Shattered Pixel Dungeon** (`ui/Compass.java`): the arrow to the exit is a small thing of its own place in a corner, over whatever is there. Rejected: ours says the way by where it stands on the edge.
- **Brogue CE** (`brogue/Movement.c`, `travelRoute()`) and **DCSS** (`travel.cc`, `do_interlevel_travel()`): the way back is a key that walks it, with no mark on the map. Nothing to borrow.
- **Don't Starve Together** (wiki, "Map"; `docs/REFERENCE_DST.md`): the way home is on the map, a screen of its own. Rejected since `hud-clarity`: whoever is new does not know that they have to look.

## Decisions

- **D1. It steps, and does not go away.** A window goes in a moment and a friend may stand there as long as they like. The name is as wide as four arrows, so six steps of eleven pixels each way are enough for one, and for two side by side.
- **D2. The arrow and its picture move as one piece.** They are 10 px apart along the way in, and clearing only the arrow left the picture on the letters.
- **D3. Only names that are drawn** (`RunHud.name_rects(true)`), as for the friends' arrows, which keep off this one: the raft's arrow finds its place first, and theirs after it.
- **D4. Not the mark over a roof in view.** That arrow means the roof it stands on.
- **D5. `RunHud.metered_body`** says whose meters are in the window, and what floats over a body asks it. The rule of `tu-sed-es-tuya` is about that window, not about who holds the keyboard.
- **Solo.** One player offline has no name over anybody, and the arrow is where it always was.
