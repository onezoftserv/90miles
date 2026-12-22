# Design: pa-donde-queda

## Decisions

**D1. The player says it, in the line there already is.** No arrow, no mark on the screen: finding the place is the island's first walk, and the way is all it lacked. The libreta's map page draws the place once it has been seen, as before.

**D2. Eight ways.** `el-parte-del-ciclon` named the longer side only, on the idea that the roof shows long before the corner matters. Measured, it does not: a keeper's house 22 tiles east and 13 south never comes into the picture of a player who walks east. Between two ways when the shorter side is at least half the longer. Rejected: how far ("a treinta pasos"), since nobody judges it from a beach, and the walk tells.

**D3. The standard faces speak too, where their place matters on arrival.** The family's house is shelter with a clock running, and the keeper's house has the only person on that cay. The bird colony, the mangrove and the reef's traps stay without a line: none is needed on arrival, and a line on every landing would be read on none.

**D4. A line never says "look".** What is out of the picture is said as seen from the raft on the way in, or as known: "Desde la balsa se veía un hoyo azul".

**D5. A variant still never borrows the standard's line** (un-barco-a-la-vista): the hotel has no family and the dark house nobody living in it.

## Reference games

- **DCSS** (`spl-transloc.cc`, the gravity message of Gell's Gavotte): the log names one of eight ways in a word. Borrowed: eight words, and in the sentence.
- **Shattered Pixel Dungeon** (`ui/Compass.java`): a needle on the HUD turns toward the way out. Rejected as a mark on the screen; the raft site's needle is the only one this game has, and it is for going home.
- **Brogue CE** (`Items.c`, magic mapping): what is out of sight is told by drawing it on the map. Rejected: the map here is drawn by walking.
- **Don't Starve Together** (wiki, *Directional Sign*): a place out of the picture is pointed at in the world, by whoever has been there. Borrowed: the pointing comes from a voice in the world and not from the interface.

## Risks

- On a long reef the blue hole can lie 99 tiles off to the east and 14 to the south: "este" is right for most of the walk and the hole's sign and colour finish it.
- Two lines on the storm cay's landing: the storm's goes first and whole, the house's waits for it.
