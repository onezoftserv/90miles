## Context

`NpcChoices` already ends a talk with choices (Caridad's letter, the señora's questions, the captain). `JOIN_PARTY` already brings Ramón along when his photo is paid.

## Reference games

- **Brogue CE** (`Movement.c`: `playerMoves` asks "Free the captive?" before `freeCaptive`, which calls `becomeAllyWith`): a shackled ally joins only after a yes, and no is free. Borrowed whole as an idea.
- **Shattered Pixel Dungeon** (`DriedRose.java`): the ghost ally is a thing you choose to call, with its own needs. Borrowed: company is a choice, not a contact.
- **DCSS**: allies come from a god or a spell the player chose. The same.
- **Don't Starve Together** (wiki: *Pig*, *Chester*): a pig follows when given meat, never by standing near. Yunior's meal already works so.

## Decisions

- **D1, the choice is data.** The `join` state ends with two choices; "Vente conmigo" gives `JOIN_PARTY`. A `join` state with no choices joins as before, so the code has one rule for any later companion.
- **D2, the needs are said before the question.** Every deal already names what its companion does and asks for, in their own voice. No list of numbers is added.
- **D3, "Todavía no", not "No".** They stay, and there is no morale price: saying no to someone with a broken ankle is already felt.
- **D4, asked again in short.** A later talk plays one `join_again` line with the same choices, never the whole greeting.
- **D5, in a party anyone may say yes.** The first yes brings them; an answer that comes after finds nobody standing and does nothing, as every choice.
- **Solo.** One player offline answers alone; `test_vente_conmigo_solo.gd`.
