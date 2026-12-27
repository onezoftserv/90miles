# Design

**Reference games.** From memory, not read again for this change: Shattered Pixel Dungeon's settings on a phone are pages of rows as high as a thumb, with a slider of notches for each volume. Borrowed: the notches seen before the number, which the game already had, now at a finger's size. Rejected: sliding them. A finger that scrolls or comes to rest there would change the volume, and two buttons with a step each never do. Don't Starve's phone edition keeps one page of settings with an arrow at each side of a value: the same idea as our "-" and "+". Brogue CE and DCSS change their options in a list by letter, or in a file; nothing to take.

**D1. In the middle, not a page.** Ajustes, Sonido and Comodidad fit whole in the picture at 32 pixels a row, so nothing scrolls and nothing is hidden. They stay in the middle and as tall as what they hold, because in a run Ajustes has four rows less and a page would be half empty. The credits are far longer than the picture and take all of it.

**D2. The cells inside a box of their own.** A row in Godot gives each thing in it the size and the scale it wants, and would draw the cells at their old size. They stand in a plain box twice as big, which the row places.

**D3. A window that is a layer.** The lost connection is drawn over the whole game by a layer, which has no theme and no size. What is laid out is its frame, found by its name.

**D4. The line with nothing on one side.** Ajustes separates the player's rows, the screen's and the rest by two lines. A phone has no screen's rows, so one of the two goes.

**Solo.** A player alone meets all of it but Unirse and the lost connection; the test that lowers the volume in a run has one player.
