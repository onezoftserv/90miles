# Design

**Reference games.** From memory, not read again for this change: Shattered Pixel Dungeon, made for phones, draws its interface at a zoom picked from the screen's density, so that a button of 16 to 20 of its pixels is about 45 dp high whatever the phone, and a window that does not fit scrolls. Borrowed: one least height for whatever is pressed, and windows that scroll in the middle with their buttons in sight. Rejected: a zoom of its own for the menus, because our picture is 640×360 on every phone and its pixels are part of the look. Don't Starve's phone edition keeps the computer's windows and makes their buttons bigger, with left and right arrows beside a value: the same two ideas. Brogue CE and DCSS have menus of rows picked by a letter; nothing to take.

**D1. After the scene, not instead of it.** A second set of scenes for phones would have to follow every change to the first. `PhoneFrame` hears of each node that enters the tree; a window `FingerMenus` knows is laid out again right after its `_ready`, when its script holds its nodes and before anybody fills it. The scenes and their scripts change in nothing, so a computer cannot notice.

**D2. The theme does most of it.** A `Theme` made from the game's own when it is first asked for: the large letters by default, and every box of a button, a field, a tick or a picker with margins that make a row of 32. Whatever a window creates later (the oficios, the keepsakes) is a finger high with no code of its own. Colours and windows are looked up in the game's theme, since this one does not have them, so the paper and the dark look of a run both work, and a new colour there arrives here.

**D3. 32 pixels and 4 between.** 6 mm and 7 with the gap on a 6.5 inch phone. Android asks for 48 dp, which is 40 of our pixels there: seven oficios would no longer fit without scrolling. A tap already goes to the nearest button within 14 pixels (`con-los-dedos`), so what a finger can miss by is more than what is drawn.

**D4. Dragging by a button.** A button keeps what lands on it, so a list full of buttons could not be dragged. On a phone the button a finger lands on lets the touch through to the box that scrolls it; Godot lets go of the button when the finger has moved 8 pixels.

**D5. Back in the bar.** Beside the hand it stood half over the menus' lower right corner. In a menu it is now where the hand is in play, off the picture; with no bars there is no such place, and every menu has its own Volver or Salir, besides the phone's own gesture.

**Measured, not looked at only.** `FingerChecks.slips` says what in a window is under 32 pixels, off the picture, on top of something else, or cut. The tests ask it about every window in both languages, each oficio, keepsake, boost and ending in it; `tests/manual/phone_menus.tscn` asks the same with a picture of each.

**Solo.** Everything here is met alone and offline except the invitation; the test that goes from the name to a run by fingers has one player.
