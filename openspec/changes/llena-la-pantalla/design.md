# Design

**Reference games.** Shattered Pixel Dungeon, the one of the three that lives on phones, zooms its world by whole numbers from a default for the screen's density and lets the player move it, and its world is as wide as the screen shows (`PixelScene.java`, from memory: the checkout was not at hand). Ours is a fixed picture that every player of a group shares, so it can only grow. Brogue CE stretches its fixed 100×34 grid to the window, whatever the scale. Our notes on Don't Starve Together say nothing of a phone. Borrowed from Brogue: a fixed picture that fills what there is. Rejected: a wider view on a wider phone, which would let one player of a group see more than the others.

**D1. Whole wherever whole is good.** Even dots are what the art is made for (`docs/ART_RULES.md`). A screen that a whole number fills to nine tenths or more keeps it: 1080 pixels tall is still by far the commonest.

**D2. Even at any size.** Nearest at 3.56 makes some columns three wide and some four, and a walking figure shivers. Linear alone makes everything soft. `even_dots.gdshader` moves the point it asks for to the middle of the dot, except within half a screen pixel of its edge, so linear mixes two dots in one pixel of the screen and nowhere else. It is one read of the picture for each pixel, as before. At a whole number it gives exactly what nearest gives, and there it is not used at all.

**D3. Nearly square screens.** On an open Fold the bars at the sides go and the buttons stand on the lower corners, as on a 16:9 phone. Below the picture there is as much black as before, and the lowest buttons are in it. The four small ones at the upper right hang from the picture's top and not from the glass's, or they would stand on the friends' names.

**D4. The buttons' pictures stay whole.** They, the bag's things and the letters of the test copy are drawn at the screen's own pixels, a whole number of them for each dot.
