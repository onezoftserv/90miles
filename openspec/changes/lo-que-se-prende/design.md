# Design

## Decisions

- **D1 The place of a light is data beside its picture.** `lamp_offset` was there; `exhaust_offset` joins it. The dial's window is a constant of `RadioSet`, which the contest's view reads too, so the two can never point at two places. A test reads the pixel of the picture under each of them: it must be the lamp's unlit glass. Whoever paints the picture again and moves the lamp breaks that test, not the game.
- **D2 The picture is unlit.** The cave's radio had its dial painted bright, so it looked on with no battery. The picture now has the dark window and the game lights it.
- **D3 What burns is drawn unshaded**, as the windows of the houses are (`WindowLights`). The smoke is not: it is a thing in the night.
- **D4 The generator's smoke** is three puffs that leave the chimney one pixel wide, swell to three, lean four pixels with the breeze and fade. Whole pixels, no curve.
- **D5 Food is not shrunk.** The pieces on the stick were the bag's icons at ten sixteenths of their size, the only pictures in the game with pixels of another size. On a real spit they hang at their own size, three of them eight pixels apart, over the flame instead of in it.
- **D6 One pot.** The stove at sea drew three rectangles for the pot. It is the same pot a player carries from the fire ashore, so it has the same picture and the same three levels of broth.
- **D7 The net in two sizes**, by how wide the animal is drawn: 27 px for a crab, a rat or a gull, 41 for a dog or a pelican. It is open between its threads, so the animal shows, and it stands at the feet of the animal's picture, in the air too. It has no closed outline: a line round every mesh would be a black sheet.
- **D8 Left as they are.** The drone's lamp, the cutter's searchlight, the soldiers' glint, the tide mark's water, the rope of the fisherman's boat: looked at, each falls where its picture has it. The smouldering scrub's smoke belongs to the fire's change.

## Reference games

- **Don't Starve Together** (wiki pages "Crock Pot", "Fire Pit"): borrowed, that what cooks is seen on what cooks it. Rejected: a different picture for each dish on the fire; the item's own icon says it.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: nothing cooks or lights up over a picture there; nothing to take.
