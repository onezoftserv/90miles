# Design: que-se-lea

The bubble is drawn in the world, under the HUD's layer, so its plate is taken into the HUD's pixels the way the interact prompt already does it (`InteractPrompt.to_hud`, `InteractPrompt.avoid`). The prompt of the bubble's own session is asked, so two sessions in one process do not mix.

Of the places that just clear a window or the picture's edge, the nearest one that touches nothing is taken. The tail stays over the speaker, so the plate moves at most half its width less 6 pixels. When that is not enough the plate hangs under the speaker, tail up, and once settled there it stays while there is room, so it does not jump when a notice comes and goes. With no room there either it keeps its usual place.

The night has two parts. The tint is a `CanvasModulate`, which an unshaded material leaves out. The darkness is a layer over the world, so its shader gets the plates of the bubbles (8 at most) and leaves those rectangles clear. What is said is heard, so a teammate's cry or the loudhailer can be read in the dark; the speaker is still not drawn.

Rejected: drawing the bubble over the HUD. It would hide the meters, and a bubble has to stay under the screens that open over the run.

## The reference games

- **Shattered Pixel Dungeon**: `effects/FloatingText.java` (`push`) moves an older floating text up when a new one over the same cell would cover it. Our bubbles already do that with each other; here the same goes for the windows.
- **Brogue CE** and **DCSS** write what is said in a message line, never over the map, so there is nothing to borrow.
- **Don't Starve Together** draws speech over the head, with nothing found about its place at the screen's edge.

## Solo

The bubble and night tests run with exactly one player, offline.
