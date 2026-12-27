# Design: que-se-vea-de-lejos

## How it was looked at
The game's picture is 640x360 at a whole multiple, so what counts is how many of those pixels a thing has. On a 1366x768 laptop one of them is 2 of the screen's (0.45 mm on a 14 inch one); on a 1080p television it is 3 (1.9 mm on a 55 inch one). Somebody with ordinary sight tells one minute of arc: at 2.5 metres that is 0.73 mm, and a letter is read with ease at three times the smallest one can make out. So a letter of 8 pixels on the television holds, and one stroke of 1 pixel in a colour close to what is behind it does not.

Microsoft's guideline XAG 101 asks, at 1080p, for 26 pixels on a console, 18 on a computer and 18 on a phone (100 DPI), and that text can be made larger. Our 8 pixel letters are 27 there. At 1366x768 they are 18. So "Normal" passes, and what was missing is the second half: larger, everywhere it matters.

## Decisions

**D1. One switch, the one there is.** "Letra: Grande" now reaches the whole of the run's screen, and there is no second slider for the HUD. Whoever wants large words in a conversation wants a large number beside Salud, and a second setting is one more thing to find. This takes back decision D5 of `la-ficha-en-grande`, which kept the meters, the clock, the weight and the digits small so that nothing would move: from the sofa nobody can read them.

**D2. Every window keeps its corner.** The eye goes to a place, not to a word. The meters grow down and keep their 132 pixels of width: the word and the number take eight pixels from the bar, and the bar grows in height instead. The clock's window becomes narrower, with the day's strip under the words at twice its width, and that gives the compass and the weather their place beside the friends. A weather in two rows reaches down beside the goal, so a long goal stands more to the left while it lasts. The crew's list is four pixels wider.

**D3. What makes room.** The top band has room for two rows in large letters, not three, so the miles of the journey leave the screen: the libreta has them, and the row still shows its name for a moment when an act begins. At the left, eight rows of large letters end at y 130 and a trade starts at y 80. The window that the player opened wins, and the meters go back to small letters while it is there: the first seven rows are seen over it, in the letters the game was drawn with, and nothing has to scroll. With eight or more, which takes three things wrong at once and Ánimo falling, the last ones are covered, as they were before with "Grande". The words beside the rows reach the middle of the view, where a boss, the goal and the sea write too: a word that would be cut waits, as it already did for a note. The raft's window and the companions' already leave in that case.

**D4. The digits of a slot are doubled, not written in another font.** They are drawings of 3x5 pixels with their own outline, and there is no room for a letter of 16 beside a picture of 16. Twice their size they are 6x10, and the picture stands 3 pixels up and to the left so that it is still seen. The key of the slot stays small: it is on the keyboard. The bag on a phone's glass has a size of its own already.

**D5. Strokes of two pixels for whatever warns, always.** The marks over a creature's head are not text, so they do not wait for a setting. Two pixels of colour inside a dark line is the least that is seen from the sofa over sand, sea and grass. They are drawn in one place (`CreatureTell.draw_exclamation`), so a new creature gets the same, and lines take `CreatureTell.STROKE_PX` and its outline.

**D6. Words drawn by hand ask where to stand.** The two fonts hang from different lines: a capital of the large one ends five pixels over its line and one of the small one stands on it. `Letra.base_y(plate)` gives the line that puts the capitals in the middle of a plate, and whoever draws words with `draw_string` uses it.

**D7. A left-hander's stick begins under the four buttons.** They came down to make room for the friends, and with "Modo zurdo" they are at the stick's side. A thumb that meant to walk would have opened the map. The stick rests a hundred units lower, so nobody loses room they use.

## Reference games
- **Don't Starve Together** (wiki and community): it has a slider for the size of the HUD, from 0 to 10, and the complaint that stays is that even at 10 it is small on a television, and players ask for a plainer font and larger numbers. We take the idea that the size is the player's, and from the complaint that it must reach the numbers.
- **Shattered Pixel Dungeon** (from our earlier notes; `reference/` is not in this checkout): its interface has a scale of whole steps, like ours, and its compact and large layouts move windows instead of only enlarging them. That is D2.
- **Brogue CE and DCSS** (the same notes): a sidebar in the letters of the whole game, so making the font larger makes everything larger. We cannot give a third of the picture to a sidebar, so windows make room for each other instead (D3).

## What is left as it is
- The panel of the night sky: it is a drawing of the sky, and its words are large already.
- The icons of the meters and of the statuses, 7x7: their word is beside them.
- The menus, the map and the first window: the next change, with the layouts that the phone has for them.
