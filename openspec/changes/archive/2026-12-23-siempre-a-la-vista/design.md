## Reference games

- **Shattered Pixel Dungeon** (`gameOver` in `GameScene.java`; `MenuPane.flashForPage` in `MenuPane.java`): the "new game" button comes up with the banner, so it cannot be seen before the end has been. The journal's button flashes while a page nobody has read waits inside. Borrowed: both, as a wait that ends when the page has said its piece, and as a badge that stays still (a flash would need "Reducir destellos").
- **Brogue CE** (`gameOver` in `RogueMain.c`): the end waits for Space, Escape or a click, and answers any other key but `i` (the pack) with a reminder. Borrowed: a press made for the end. That a press from before never counts is our own. Rejected: a key of its own, since a gamepad has one button for yes.
- **DCSS** (`more()` in `end.cc`): the end is read page by page. Rejected: prizes shown one by one are the pleasure, and one press shows them all.
- **Don't Starve Together** (wiki: Loading Tips; `docs/REFERENCE_DST.md`): what to try stands in the same place each time. Borrowed: the goal's plate is the title's, in one place.

## Decisions

- **The plate is under the list, over the buttons**, because the eye ends there and the hand is there. At the top of the list it would push away the player's own fate, which they look for first.
- **The list's height is what is left.** The window already keeps itself inside the screen (`en-que-paro`), so the plate needs no number of its own: with a party, its extra row of totals and a guest's note, the list still keeps more than 90 px.
- **On a phone the plate stands at the foot, left of "Otra vez".** Its rows and buttons are twice as tall (`con-el-dedo-al-final`), and a plate of its own row took a fifth of the list. Beside the two buttons it costs the list three pixels.
- **A press on the list is let through.** A finger moves the list by pressing it, and there is nothing in it to press. It still brings the prizes out, since whoever scrolls wants what is below.
- **`accepts_presses` does not change.** What stops a press is `_input`, where every key, button and click passes. A test or a page that asks whether the 0.8 s are over gets the same answer as before.
- **The first press shows, the next one acts.** The other way was to make the buttons wait for the last prize, up to 2.6 s of nothing for somebody who has seen them.
- **The fade is asked, not timed.** Its length belongs to `fade_tuning.tres` and is being redrawn by another change.
- **The points' badge stops once the raft's page has sold something**, as on the page itself. Names are for fun, and a badge that is always on says nothing.
- **"Sobrevivió (se fue en: Balsa)" stays**, though the heading says it too: nowhere else is the way off named.
- **Solo** is the whole case: "Tu oficio" and "Tu pinta" stand on a lone player's summary only, and a party has them in its lobby.
- **No difficulty number moves.**

## Risks

- Two rows of goal, a full party and large letters leave the list short. `test_siempre_a_la_vista.gd` measures every goal the game can name in both languages, and the fullest page.
