# Design: los-menus-en-grande

## Decisions

**D1. The phone's layouts, not a third set.** `FingerMenus` already takes each window from the scene a computer shows and lays it out again in large letters, with its tests of what fits in two languages. A computer asks the same thing of it. What changes is the height of a row: `TALL` (32) is a fingertip, and `ROW` (24) is a large letter with its edges, which is all that a key or a mouse needs. `row_px()` is the one place that says which. The windows that would have to scroll at 32 mostly fit at 24, and that matters more here, where scrolling costs presses.

**D2. Only for "Grande", window by window, as it is made.** `GameShell` listens for nodes entering the tree and lays a known window out when it is ready, as `PhoneFrame` does on a phone. With "Normal" it does nothing at all, so there is no way for a window to be a pixel off. A test makes all 22 windows with and without a shell and compares each piece: its place, its size, its letters, whether it shows.

**D3. What a glass needs stays on the phone.** Three kinds of things were in those layouts for a finger: buttons that send instead of copying, the arrows of "Tu pinta" as buttons of their own, the two boxes of Comodidad that only a phone has; and things taken away because a phone has not got them: the screen's settings, the file of a report, the list of keys. Each is behind `TouchNames.on`. The run's menu stays one column on a computer, because a column is walked with one thumb and two columns are not.

**D4. A text is read on with the keys.** On a phone a finger drags what is longer than its box. On a computer that box takes the focus while there is more to read, shows a button's ring drawn inside its own edge (outside it, the box itself would cut the ring; the rows of every list have theirs inside too, on a phone with a gamepad in hand as well), and up and down move it two rows at a time; at its end the press goes on to the next button. A box where everything is seen takes no focus, so nobody stops on it for nothing. The log under the endings of "Recuerdos" has a box of its own for that: in one box with the endings, its last rows could be seen only with a mouse.

A stick tells the game about a press again with each small move past its dead zone, so one push went by several steps and whole paragraphs with it. `ReadOn` counts one step a push, and a direction that is held goes on by itself after 0.4 s, which keys always did and a gamepad never did. The credits, the report, the libreta and the summary had the same fault with "Normal", and take the same mend. What was held from before the summary could be seen does not count: whoever dies walking still pushes the stick, and "No skipping the summary" drops it.

**D5. The map stands still.** Dragging a map with a stick is a mode of its own to learn, and whoever plays from the sofa wants to know where the well is. The whole island is always in sight, at the largest whole number of pixels a cell that fits, and the names at its side ring their marks on the chart when they are pressed, as on a phone.

**D6. The size is picked and seen.** A window that is already open cannot be laid out backwards, so it is made again and opened where the player was: Ajustes with Comodidad in it, the first window with the name as far as it was written. The run's menu is made once a run, so it alone goes to large letters and back in place (`FingerMenus.follow`).

**D7. The first window's button is large before it is pressed.** Whoever needs it must be able to read it. It is under "Listo", so Enter and the keyboard's first press do what they always did, and the name still has the focus. On a phone, where the window is already in large letters, it is not there.

**D8. The title goes straight across.** With two columns, right from "Jugar a solas" took the nearest button by distance, which was "Controles" in the row at the foot. The two columns now name each other as neighbours. A phone with a gamepad in hand had the same fault, so there it is mended too.

## Reference games
- **Don't Starve Together** (community wiki and forums, our notes in `docs/REFERENCE_DST.md`): its HUD slider does not touch the menus, and players on a television complain of the menus' letters too. From that we take that one choice must reach everything.
- **Shattered Pixel Dungeon** (from earlier notes; `reference/` is not in this checkout): its interface scale reaches the menus as well as play, in whole steps, and its windows change their layout for a wide or a tall screen. The idea of one window with two layouts, chosen by what the player has in front of them, is the same.
- **Brogue CE and DCSS** (the same notes): one font for everything, so enlarging it enlarges the menus, and long texts are read on with the arrow keys and Page Down. D4 is that habit.

Microsoft's guideline XAG 101 asks that text can be made larger, and does not leave the menus out.

## What is left as it is
- The picture of a sight, of an ending or of a cay, and the drawings of the oficios: they are pictures.
- The line that covers a load is large for everybody already.
