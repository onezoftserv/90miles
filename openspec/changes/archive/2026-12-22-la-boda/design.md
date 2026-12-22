## Context

`la-cola` built the wait (`ChoiceData.after_s`) and people as a set piece's look. The other balseros' NPC already has credits lines read from run flags.

## Goals / Non-Goals

**Goals:** a good moment that costs what the game is about, time; something from the middle of the run that comes back in the credits.
**Non-Goals:** a cutscene; dancing; the couple joining the party.

## Decisions

- **D1. Half a day, not a whole one.** The table says "a day". A day is 720 s and a stay on the coast cay is about 500, so nobody would ever attend. 360 s takes the party from the morning to the end of the day; sleeping or a siesta shortens it, and the party works meanwhile.
- **D2. Rum moves it up.** The only bottle that matters at a wedding. It is a real price: rum is medicine and trade goods.
- **D3. They wait for the guest.** The set piece keeps a due choice until somebody comes, which here is the joke too.
- **D4. The robbed do not invite.** They are the same people as the camp (the village always has it), so the camp's flag closes the wedding to thieves.
- **D5. In the credits of every ending,** `devuelto` included: they married whatever happened to the party. Only those who stayed or poured; well-wishers were not there. The line belongs to the other balseros' NPC, by its built credits role, so no ending file changes.
- **D6. Solo** is the same: no choice needs a second player.

## References

- **Shattered Pixel Dungeon, `Ghost.java`**: borrowed, a sad or happy small story met once, with its own ending. Rejected: a reward chosen from a list.
- **Brogue CE, `Architect.c` blueprints (the goblin warren's feast)**: borrowed, a place caught in the middle of something that is not about the player. Rejected: hostility.
- **DCSS, `dat/des/portals/` with timed entrances (`bazaar.des`)**: borrowed, an event with an hour, which you make or miss. Rejected: missing it for good.
- **Don't Starve Together, wiki page "Year of the Gobbler"** and its feasts: borrowed, a table that lifts everybody near it. Rejected: a season event.

## Risks / Trade-offs

- 30 Ánimo for a wait that costs nothing else is generous to a party that was staying anyway; it is one village in five and a run has one village at most.
