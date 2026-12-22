## Context

A conversation belongs to the player who pressed the key, and a notice is drawn on each player's own screen. So "tú" is right with one player and with four; "ustedes" is only right with several, and the game cannot assume them.

## Decisions

- **One wording, no new variants.** A line for one and a line for many would double the texts and the translation for little: the capture scenes keep theirs because there the party stands in one row before the captain.
- **Usted for Caridad.** She already says "A usted, quién sabe" and "vuelva cuando oscurezca". Her plural orders become "Siéntese", "Tráigame los dos".
- **Facts instead of verbs where the doer may be someone else.** "El bote de la familia 'tá amarrao" is true on every screen; "Amarraste" is only true for whoever held the rope. The same for the crabs' feast ("Mientras se jugaba").
- **Officials keep the plural.** "Permanezcan donde están" is a formula read from a loudhailer, and that is the joke. The American cutter's "de uno en uno" was not a joke when one person was in the water, so that line only warns that the deck is slippery.
- **Rosita's chair stays.** "Se sientan to's o no se sienta ninguno" is the rule of that ending, told to whoever asks.
- **The people of a cay may speak to each other.** "¡Guarden to'!" is one balsero to the others.
- **The test skips by condition, not by file**: a state or a line behind `PLAYERS_AT_LEAST` 2 is a party's. The few others are named with their reason.

## Reference games

- Shattered Pixel Dungeon: its Spanish (`messages/actors/actors_es.properties`) speaks to the hero as *tú* from end to end and never says *ustedes*. Borrowed: one form of address for the whole game.
- Brogue CE (`src/brogue/Monsters.c`, its `message()` calls) and DCSS (`dat/database/monspeak.txt`) say "you" to the one hero in English, where the question never comes up. Nothing to borrow or reject.
- Don't Starve Together (wiki: "Characters", "Don't Starve Together"): with several players each character still comments on what they themselves see, not on behalf of the group. Borrowed: a notice is written for the one who reads it.

No text was taken from any of them.

## Risks

- A thread working in parallel may add a line with "ustedes": the test names the line, and the fix is one word or, when it is for a party, its condition.
