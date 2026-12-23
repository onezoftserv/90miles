## Reference games

`reference/` is not cloned in this checkout, so the games are named from what earlier changes recorded: no file of theirs and no wiki page was opened for this one.

- **Don't Starve Together** (wiki pages *Controls* and *Crafting*, and "Examine lines" in `docs/REFERENCE_DST.md`): there is no tutorial, but the hovered thing always shows what each button does to it, attack included. Borrowed: the key that hits stands beside the weapon in hand, not only in a page. Rejected: showing no controls at all to a newcomer.
- **Brogue CE** (`IO.c`, `message()` with `REQUIRE_ACKNOWLEDGMENT`): what must be read is not lost to a key pressed for something else. Borrowed: the page with the keys cannot be pressed away. Rejected: stopping the game until it is acknowledged, since ours never pauses.
- **Shattered Pixel Dungeon** (`WndInfoItem`): an item's words come in a window that stays until it is put away. Borrowed: that, for a tap on V. Rejected: a window that takes the input.
- **DCSS** (`delay.cc`): long work says what it is and is interrupted by danger. Borrowed: the player hears the length before committing. The interruption is already ours.

## Decisions

- **Two rules for the page.** Any page of the libreta ignores a press that had something to do (the prompt offered something, or a note or window took it). The how-to page also ignores the rest, because pressing E at nothing is what a person who does not know the keys does. It lasts about 12 s at the foot of the screen and holds nothing up.
- **A page waits under a sign's note** instead of being thrown away with every page behind it.
- **"Pegar" on the item line, ashore only.** At sea the key swings at nothing. With nothing in hand the line is not there, and the page has already said it. When the line has no room for the key and for giving to a teammate, the key stays.
- **"Espacio"** is written out in Spanish: the bar carries no name, so "Space" told a Spanish reader nothing, while Shift, Ctrl and Esc are printed on their keys.
- **A tap is under 0.35 s.** Longer, and the player was reading while holding, so it goes as the key comes up, as before. The chip says "[V] Cerrar" while the card stays. "A step or two" is 24 px. The arrows and Esc put it away too, so it never lies over a window being used. A danger is a blow (3 of health at once), a grip, a new alert on the notice row or a call at sea; thirst is not. "Un toque en vez de mantener la tecla" is untouched: only a press closes it, since that player asked for exactly that.
- **The feet.** The domino lock already names its arrows on the row that turns the tile, and the sky page on its foot, so those two keep their words; the domino's row now draws a gamepad's arrow as the arrow alone, as every foot does.
- **"%s: poca confianza, to' más caro"** in place of a verb that would need a plural.
- **Seconds from 4 s on, rounded up**, from `hold_time_for`, which the ring already counts with, so a machete or a skill shows in the number. A site that several can build has its own bar and says nothing here.
- **"Toma 20 s", not "Mantén 20 s".** Work at the bench is not a hold: it goes on by itself while the player stays near. The number counts the tool, the skill, wet hands and no energy (rope then takes 80 s). Raft jobs say it too.
- **Which way to go.** The paddle at the raft's right edge takes it right, so "vete pa' la derecha y rema" is both the place and the way. The waterspout's and the cutter's lines already read left and right.
- **F24, "Ánimo: Visiones" at 100.** The visions are real: sunstroke, a beach mushroom and too much rum each force a minute of figures and false arrows, whatever Ánimo is. Only the name was wrong, because the notice read the meter's mark. It now says "'Tás viendo visiones: no to' lo que ves 'tá ahí." The mark itself and the visions that come with a low Ánimo are as they were.
- **"[V] Info"**, and "Item info" on the controls page, because "card" said nothing to an English reader. Spanish keeps "Ficha".
- **Solo.** Everything here is one player's own screen. It works offline with exactly 1 player, and in co-op each reads their own.
