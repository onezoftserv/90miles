# Design: el-dedo-apunta

## Reference games

- **Shattered Pixel Dungeon** is the one made for a phone: a throw or a wand asks for a cell and the next tap on the map is the cell (`GameScene.selectCell`, `CellSelector`). Its map stands still while the player chooses. Ours moves with the friend, and a tap there would be under the hand that has to press. Borrowed: any cell in reach can be chosen, not only the last one.
- **Brogue CE** (`chooseTarget`) and **DCSS** (`direction_chooser`) move a cursor cell by cell and snap to the monsters. Rejected: two steps for a help that is about a moment.
- **Don't Starve Together**: a ghost haunts what it stands by ([Ghost Characters](https://dontstarve.wiki.gg/wiki/Ghost_Characters)), so there is no spot to choose. Ours stays with the friend. Nothing borrowed.

## Decisions

**D1. The stick leans; no tap on the picture.** The three buttons are already named on screen as a gamepad's, and the faint cursor shows where the stick looks; no line says it in words. A tap would need a second way of doing the same thing, and the lower corner on the stick's side, nearly a quarter of the picture's width, belongs to the stick.

**D2. The way is 92 of the glass's units, twice what it takes to run.** With 46 a tile would be under a millimetre. Where the glass ends sooner, all of the reach is in what is left, as it is for running.

**D3. It starts where the game begins to read a stick.** The game's actions ignore the first fifth of a stick's lean. Without counting that, the first millimetres of the thumb would do nothing and the rest would hurry.

**D4. A step short at the end.** The host takes a spot up to nine tiles from the friend as it sees them. Exactly nine was refused about one time in four by rounding alone, and more often with a friend who walks away. The glass stopped at about eight and a half, and `el-amigo-camina` takes it to seven and a half; the mouse and a gamepad stop at eight and a half (`seguir-sin`).

**D5. A crab walks.** It has a body, and its stick is a walk like the living's. Changing into one with the thumb down goes on from there.
