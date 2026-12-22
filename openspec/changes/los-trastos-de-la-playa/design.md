# Design

## Decisions

- **D1 The person is the ruler.** A bench is two people wide and hip high; a chest is low and wider than a person; a fridge is over a shoulder; a person fits in the bed and in the hammock; the tide's staff is over a head. A pot, a wet page and a candle stay small, because they are. Rejected: the same growth for everything, which only makes the old problem bigger.
- **D2 The picture grows, the place does not.** Every picture stands bottom-centre where the old one stood and grows up and to both sides. Cells, reach, seats and colliders are read from the same numbers as before. What reaches past its cell is thin (a post, a mast, the hammock's trees) or low.
- **D3 Seen a little from above.** Each thing shows its top over its front, lit from the top left with the right end in shade, so a bench has a table to put tools on and an open chest has an inside.
- **D4 A sign has a face and a post.** At ten tiles a letter is noise, so what tells a sign is its outline: a wide pale face on something that holds it up. Each look keeps its own shape (a board, crossed sticks, a piece of wall, a plate, a radio, a mast, a piling, an arrow). Words are few and thick: the ones on the wall and on the plate are read, the ones on the official board are only lines, rubbed out by the salt. It says nothing and that is the joke.
- **D5 The tide mark stands up.** A flat notched stone was read as one more rock. It is now a staff with a pale face, and the water goes up the face by the same level as before; the warning ticks go beside it. A thing over a person's head has to be sorted by its feet, so it is a node of its own among the people. The keeper under it keeps the wet sand on the ground.
- **D6 The board reaches past its tiles.** Its rider's two tiles are the rule and stay. The picture is 40×48 with the hull centred on them and the sail to one side; the bow ripple and the small wake move out 8 px so the water breaks at the drawn nose and tail.
- **D7 The state is read first.** What a look says (baited, full, robbed; drawer one, two or three; water or none; open or shut) is the brightest or the darkest thing in the picture: silver fish in a dark trap, a drawer out over its shadow, light water in a blue tarp.
- **D8 One painter, whole pictures.** `trastos.py` closes each picture with its own dark line, and the recipe copies it as it is. The pack's barrel stays for the car's drums, which use it still.
- **D9 The things seen adrift** (a bed, a cooler, a domino box, flowers, a board) are cut from the same sheets, so their cut-outs move with the new pictures; the sea still covers their feet.

## Reference games

The clones in `reference/` are not on this machine; what follows is from the project's own notes and the public descriptions of those games, and only ideas are taken.

- **Don't Starve Together** (wiki pages "Chest", "Science Machine/DST", "Drying Rack"; `docs/REFERENCE_DST.md`): borrowed, that a camp's structures stand as tall as the people who use them, so a camp is seen from afar, and that a rack shows what hangs on it. Rejected: its hand-inked look, its angle, and lids that swing by themselves, since our frames are still.
- **Shattered Pixel Dungeon**: borrowed, that each kind of container has a silhouette of its own (a chest, a tomb, a heap), so what may be inside is guessed from far. Rejected: everything inside one tile.
- **Brogue CE**: borrowed, that what can be used is lighter or brighter than the floor and what is spent goes dark; the searched crevice and the dug pit do so.
- **DCSS**: its tiles keep one drawing a state (an altar, a door, a trap known or not) on one anchor, which this game already does with one frame a look. Rejected: an icon over a thing to say what it is.
