## Context

`letra-propia` made the words about 40 % narrower and `el-tablero` gave the HUD's corners their windows. What the game says to the player still came in bands sized for the old letters.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndMessage.java` lays the text out at 112 px, widens the window by 20 px at a time only while the text is too tall, then `resize`s the window to the text's own width and height. Borrowed: the window takes the size of its words. `ui/RadialMenu.java` draws a ring 140 px wide with icons at 40 % until the arc that follows the stick or the mouse reaches one, and writes the picked one's name in the middle. Borrowed: one dial for stick and mouse, dim until picked, something in the middle that points. Rejected: the full ring, the darkened screen and names only in the middle. It pauses nothing there because nothing moves; our wheel opens beside a shark.
- **Brogue CE**: `IO.c` (`printTextBox`) counts the rows a text takes at a width (`wrapText(NULL, ...)`) and widens the box until they fit the screen. Borrowed: the count decides the width. Ours goes the other way, down to the narrowest width with the same number of rows, which also evens the rows out.
- **DCSS**: `tilesdl.cc` (`render_tooltip`) draws a tip as wide as its words by the mouse and moves it to stay inside the window. Borrowed: words first, frame round them. Rejected: following the mouse; ours stand where the eye already looks.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Inspect"): what a character says is a short line over the head with no box. Rejected: ours is read over bright sand and foam and keeps its plate, now as small as the words.

## Decisions

1. **The narrowest width with the same rows.** `HudStyle.snug_px` halves its way to it. One row is as wide as its words; two rows come out about even. The number of rows never grows, so nothing gets taller and no limit of rows is passed. The answers are kept, since some windows ask every frame.
2. **Labels that break their own rows** count the space after a row's last word, so they get that space more (`Letra.label_px`).
3. **Fixed windows stay fixed.** The meters, the day's window, the crafting list and the item's card change words while they are read, and a frame that breathes draws the eye. Only what is said once fits its words.
4. **Eight windows and a disc, no backdrop.** The world shows between the phrases, because the wheel is opened when something is happening. The side phrases start at the disc and grow outwards, so the longest one ("¡Comida aquí!") never reaches its neighbour, with large letters too.
5. **What the player opened wins.** A page of the libreta comes by itself and can wait; a list the player opened can't. The page keeps its reading time while it waits, as it does for the cutter.
6. **A hint that stands waits, a line with its own time does not.** "[R] Echar una siesta" is there as long as the place allows a rest, so it loses nothing by waiting for a page of 6 s. A line told once ("Te despertó la candela") would be lost, so it still steps under the window.
7. **The prompt behind the wheel is hidden, not put away**, so a hold under way goes on.

## Risks

- Tests that measured the old fixed rects now measure the centre and the most a window may take.
- A window whose width changes from line to line can look restless: each of these shows one line at a time and is gone after it.
