# Design

## Decisions

- **D1 The person is the ruler.** Every picture was laid beside the 16×28 figure and asked what it is without its name. A car is over three people long (96×64 with its deck and drums), a billboard is seven tiles wide, a light tower is over three people tall, a well's curb comes to the waist and its frame goes over the head.
- **D2 The footprint stays.** None of these places blocks a cell, and each is used from the point it was used from. The picture grows up and to the sides from the same foot. The two that are looked down into, the pool and the pit, keep their front lip on the point where water is drawn.
- **D3 The deck is where it was.** The car's frame is 96×64 round the same 64×32 deck, so its riders stand on the car's top. Its near side hangs under the deck and the sea cuts it at the row the sheet names (`metadata/water_row`), with the hull's rect beside it (`metadata/hull`) for whoever draws a wake. Those are the two names the raft's change (`la-balsa-de-verdad`) uses. The car reaches 13 px past the deck at each end, so a swimmer at the deck's edge holds on to the hood or the trunk.
- **D4 Three cars.** The beach used the crossing's worn frames: a wreck was a car about to sink, and mending it only took the damage off. Now each stage of the care shows its own work. Three frames for the beach and three for the sea share one, the whole car, so the one that sails is the one that was mended.
- **D5 Flat things under everyone.** A pit 70 px deep that sorts by its foot hides the people north of it. `PoiData.fitting_flat` puts a fitting under the actors; the wells, which stand, keep sorting. No bush is drawn growing on the cells such a pit's picture covers (`GrowthRule.pit_cells`).
- **D6 What lies behind shows through.** The sign of a scene lands within two cells of it, and a bus stop now covers two cells. `SeeThrough` opens round a sign, a chest, a box of dominoes and a heavy find as it does round a pick-up, and round what lies on the picture's own row beside its foot (the antenna's battery). The hole round a find is as small as the find (14 px, against 20 for who stands): four finds round the generator left nothing of it. Low ridges, 24 to 40 px, open round loose finds only: a person shows over them, and a hole there would only spoil the picture. The beached car opens like any place. They join it by a group's name (`in_plain_sight`), because naming their classes there closed a ring of loads that left a scene empty. Rejected: moving the sign or the loot, which is generation, not drawing.
- **D7 The bird colony stays low.** A first drawing, 64 px tall, made a ghost of Yusnavy, who lives right behind it. The ridge now comes to a person's chest and spreads sideways instead.
- **D8 Own line, no forced colour.** The painter closes each outline itself in the palette's dark tones, so the builder has nothing left to recolour and a wood post can have a wood line beside a stone with a slate one.
- **D9 Kept as they were.** The queue's jug, bucket, bag and stone (`cola_cosas`) read at a glance and are the right size beside a person. The gull colony's sheet (`gull_colony`) is nine frames of gulls on a board: animals, which the creatures' change takes.
- **D10 Tone.** The drowned man lies as if asleep, his cap over his face, and his grave has the cap on its cross. No wound, no face.

## Reference games

The clones in `reference/` are not on this machine; what follows is from `docs/REFERENCE_DST.md` and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Set Piece/DST", "Structures", "Boat"): borrowed, that a found place is one big picture known from the edge of the screen, its loot lying round it; and that a boat is a floor people stand on with a side under it. Rejected: turning the camera to see behind a tall thing; here the thing turns see-through.
- **Shattered Pixel Dungeon**: borrowed, that a special room says what it is by one large drawing laid over several cells (its wells and altars), while the cells keep their own rules. Rejected: keeping every such drawing to the tile's height.
- **Brogue CE**: borrowed, that a dangerous or useful place is told by its colours before its shape: the pool's green water against the pit's clean blue. Rejected: a glyph a place.
- **DCSS**: its vault features are one tile each, which is what these places were. Dropped for D1.
