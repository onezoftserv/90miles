## Context

The game teaches by signs, spoken lines and the libreta, and never stops to explain. This keeps that: every fix is a line said when it matters.

## Decisions

- **D1, zero has its own lines.** `thirst_0` and `hunger_0` join the meter voices. While a meter at zero drains Salud, its line takes the place of the health lines, which blame a wound there is none of.
- **D2, a tap is the question.** The prompt already shows a ring while a hold runs. Somebody who taps never sees it fill, so the tap itself (under 0.5 s on a hold that could have worked) brings the notice. A press that finished, or was held longer, brings nothing: they know.
- **D3, tools by name.** "Más rápido: prender candela" reads as an instruction. The list names the first item by Spanish name with the capability, read from the items, so a new tool needs no script.
- **D4, keys on the list.** One foot line, for the device in use. It costs one recipe row (nine to eight at the hut's bench).
- **D5, the player's words win.** Windows that can move (the loudhailer's, the libreta's card) do; the bubble stays over the head.
- **D6, the host tells the robbed.** `CreatureWorld.take_held` emits `robbed` on the body; the session passes it to that client only. The bird that perches on the raft has its own line already.

### Reference games

- Shattered Pixel Dungeon: `Hunger.java` logs once when hunger turns to starving and again as it damages. Borrowed: name the cause when it starts. Rejected: a log to read back.
- Brogue CE: `printNutritionMessages` and `playerTurnEnded` in `Time.c` announce Hungry, Weak and Fainting by step. Borrowed: the last step is worded as the danger it is.
- DCSS: `hints.cc` explains a thing the first time it matters. Borrowed: the moment. Rejected: long texts and a mode of its own.
- Don't Starve Together (wiki: Hunger, Wilson quotes): the character speaks when starving. Borrowed: the character says it, not a panel.

## Risks

- A player who only taps sees the notice each time until their first long press: it lasts 2 s, in the notices' own place.
