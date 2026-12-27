# Un chiste, un dueño

## Why

`docs/JOKES.md` says who keeps which joke, because the second time a joke is told the player hears the writer. The list was made on 2026-12-23. Read against every text of the game again, 29 texts told a joke that is somebody else's: most came in before the list and were missed, a few after it. For example:

- Ramón and Gary greeted a known face with Rodríguez's "I know that face", and the player's own voice closed the sky "for inventory", which is what the patrol boat's loudhailer does with the sea.
- The libreta of the tenth landing told of the card with the tenth coffee free, which is the one Rodríguez offers whoever he catches often.
- Yunior took a shower in the squall, as Yamilé does; Alfredo gave a diagnosis and a treatment, as Dayana does; the fish were in a meeting, as El Recomendado's lunch is.
- Tomás never met his enemy, and neither did whoever comes from the army.

## What Changes

- Each of those texts gets a line of its own, out of the trade and the story of whoever says it, in both languages. What a line has to tell the player stays: the order into the water, the squall that is coming, the thirst.
- `docs/JOKES.md` gains the nine jokes that were found to have an owner and were not on it.
- For the jokes that have words of their own, a test looks for them in every text of the game.

Looked at and left, because it is another joke in the same words: Eusebio's familiar face, the horseshoe cay's sandwiches, Dayana's double shift.

## Impact

- Data: `dialogue/` (`meter_voices`, `voz_propia`, `ramon_talk`, `turista_talk`, `libreta_lines`, `tania_talk`, `caridad_talk`, `yunior_talk`, `garrido_talk`, `los_del_motor_talk`, `death_one_liners`, `rosita_talk`, `alfredo_talk`, `tomas_talk`), `swell_tuning`, `cutter_tuning`, `estrecho_tuning`, `sea_sights`, `hud_text`, `creatures/jet_ski`, `backgrounds/ex_militar`; the waiting line of `load_wait.gd`.
- Specs: `npcs-dialogue` "A joke has one owner" and "Rosita and the bed" (her invitation is quoted there), `endings-progression` "The landing card" (the tenth landing is quoted there).
- No number, condition or id of a line changes: whoever has read a line has read it still.
