# Design

**Reference games.** Shattered Pixel Dungeon, the one of the three that lives on phones, lets the player flip its toolbar and its indicators to the other side (from memory, the checkout was not at hand: `flipToolbar` and `flipTags` in `SPDSettings.java`, two boxes in `windows/WndSettings.java`). Brogue CE and DCSS are played with keys and have nothing of the sort, and our notes on Don't Starve Together say nothing of a phone. Borrowed: that the sides are the player's choice and stand with the other comforts. Rejected: two switches; the stick and the buttons can only change places together.

**D1. One place for each button, seen from the other side.** Every place in `TouchControls.lay_out` stays written as the right hand has it, and `_put` mirrors it. A button that moves in a later change moves for both hands, and nobody has to remember the second one.

**D2. The mirror is the glass that is free.** The camera hole takes a strip at one side. The mirror stands in the middle of what is left, so no button goes under it.

**D3. Left is still left.** The arrows for the night sky and for watching a teammate change places with the rest and then with each other.

**D4. A phone with no bars.** There the buttons stand on the picture, whose top left corner has the player's numbers and whose left side has every window's rows. The four small ones stay at the right, above the stick's reach, and while a window is open its buttons are where they always were.

**D5. Not chosen for them.** Android does not tell which hand holds it.

**Solo.** The test that walks with the right thumb has 1 player, with no network.
