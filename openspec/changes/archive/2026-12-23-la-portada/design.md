# Design

- **D1 Painted sky, drawn sea.** The sky and the shore hold still, so they are pictures; the water moves everywhere at once, so a shader draws it. Both in whole pixels of the 640×360 view and in the master palette, and a tool paints the pictures from code (`tools/art/title.py`), so a colour that changes is one letter.
- **D2 Dither, not a gradient.** Seven colours make the sky, each step a 4×4 dither. A smooth ramp would be the one thing on the screen that is not pixel art.
- **D3 A city of shapes, not a postcard.** Everybody knows the outline of a sea wall, a dome and a castle light. Nothing is copied from a photograph or carries a name, a flag or a sign.
- **D4 One material.** The title and the backdrop of the other menus used two copies of the shader's defaults; they share `sea_material.tres`, so they cannot drift apart.
- **D5 Cheap.** One full-screen pass with three texture reads, as before; no transparent layers over it (the Android thread's rule).

## Reference games

- **Don't Starve Together**: borrowed, that the menu's picture is a place of the game with something small moving in it. Its art is not looked at or used.
- **Shattered Pixel Dungeon**: borrowed, that the title is layers that go by at different speeds (its arches); here only the cloud does. Brogue CE and DCSS: a flame effect and a still picture; nothing to borrow.
