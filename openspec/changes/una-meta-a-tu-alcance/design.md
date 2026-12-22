## Reference games

- **Shattered Pixel Dungeon** (`Badges.java`, `filterBadgesWithoutPrerequisites`, `leaveWorst`): the badge list hides what asks for an earlier badge first, and of a ladder shows the next rung alone. Borrowed: what asks for a landing waits for the first one. Ours keeps one number per keepsake instead of a table of ladders.
- **Brogue CE** (`RogueMain.c`, `gameOver`): a death is one dry line of fact. Rejected; the jokes are ours.
- **DCSS** (`hints.cc`, `hints_death_screen`): the first games' closing advice goes by what the character got to do. Borrowed: nothing past the player's reach.
- **Don't Starve Together** (wiki: Loading Tips; `docs/REFERENCE_DST.md`): tips turn up while the player waits to go in. Borrowed: the title says the goal to whoever comes back.

## Decisions

- **`try_from_island` is data on the keepsake.** The furthest island a player must have reached: 0 at once (three raft crossings, getting up again, the coast guard), 3 the shark, 4 the storm key and the landing, 7 (`ONCE_LANDED`) what asks for a landing first. Endings have no file of their own to hold a number, so the two that need no landing are a small table in `Finales`.
- **It only changes what is named.** Everything opens by the same rule as before, and the Recuerdos page still lists it all.
- **The title says the very same line** as the last summary: both read the profile, whose run count picks it.
- **What the level eases, short**: thirst, hunger, coconuts and wood. The patrol and the fall stay on the Recuerdos page. The numbers come from the tuning.
- **"Se picó"** is said of a sea that gets choppy and of a person whose pride is hurt.
- **A landing's level line has no second sentence.** "Eso es respeto" is the last word.
- **The jokes** keep `docs/LORE.md`'s rule: never on the dead, always on the system, the gear and the living. `drowning_2` (the news says the sea was calm) stays.
- **Solo.** One offline player gets all of it but the client's sentence; nothing is sent.
