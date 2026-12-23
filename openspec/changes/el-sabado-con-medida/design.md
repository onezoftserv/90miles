## Context

`lo-que-toca-hoy` deals a trip from the date (`DailyDate`), `lo-que-toca-al-grupo` a second one for a party, `el-oficio-que-te-toque` a deck that goes round by the date, `las-medidas` puts medidas on a run through `next_run`. Nothing here is new machinery: it is one more thing the date says.

## Goals / Non-Goals

**Goals:** one odd day a week; everybody reads what it is before their one try is spent.

**Non-Goals:** two medidas on one Saturday; another medida for the party than for the lone player (one thing to talk about, not two); a bonus in the score; a table of its own; other days of the week.

## Decisions

- **D1. Saturday is the date's, not the clock's.** The day of the week of `DailyDate`'s date, which turns at 07:00 UTC as everything of the daily does. In Havana and Miami it begins between two and three on Saturday morning and ends the next night at that hour.
- **D2. The deck.** The medidas whose file says `on_saturdays`, in the order of their numbers. `count` is the Saturdays since 2 January 2027, which is 0; the round is `count` divided by the size of the deck, whole, and the place in it is what is left over. Each round is shuffled by hand from the last to the first with `IslandSeeds.rng_for(round, 0, &"", 0, &"sabados")`, as `el-oficio-que-te-toque` D2 does with the oficios, and never with `Array.shuffle()`. When the first of a round is the last of the one before, the first two change places. So nobody sees one twice in a row, and with seven each comes back in about seven weeks. `SaturdayDeck.of(date: int, deck: Array[StringName] = on_saturdays()) -> StringName`: the deck can be handed to it, for the tests and for the card of an old series.
- **D3. What makes `on_saturdays` true.** The careful bot, alone, on numbers 1 to 40: with the medida it lands at least half of the numbers it lands without it. The plan's first rule (the trips must not end more than one island earlier on average) was tried on all the first versions, and let every one through, also a hurricane season that landed two of ten: what a hard medida kills, it kills late. A day with one try is no place for the harshest. The table goes in the pull request of each medida and to the project's Duet chat, which owns difficulty.
- **D4. It is a rule of the day, not a choice.** The page and the lobby have no button to choose them on any day (`las-medidas`, ui-shell "Medidas before setting out"), so nobody can add a second or take this one off. What they have is the way of reading it: 38 letters do not tell a beginner that there is food to leave or a rope to tie, and here not knowing costs the day's one try. Repeating the day "por amor al arte" has it too, and gives no stamp, as it gives nothing.
- **D5. A trip gone on with keeps it.** It is in the trip's file as any run's medidas are. If the game was updated and this copy deals another for that Saturday, the file wins; and if a medida's own numbers changed, the trip is marked as finished on another series already.
- **D6. The number of the medida** goes in the twelve of the count ("challenge"), so the month's page can say of an old Saturday what it had, and a table's row too. They read it from there and never from the deck, which a later series may deal otherwise; a day with no result says none.
- **D7. The words.** Voluntary work on a day off is a joke everybody at home knows, and a wall of v1 has it whole ("TODOS AL TRABAJO VOLUNTARIO, QUE ES OBLIGATORIO"). Here the end of it is left out: they have put your name down already. It is told on the page of the day and nowhere else.
- **D8. The deal is part of the series' card:** the medidas of the ten Saturdays from 2 January 2027, beside the oficios and numbers of ten dates; a tick on one more file moves it.

## References

- **Shattered Pixel Dungeon** (`Dungeon.initialSeed`, `Challenges`, `HeroSelectScene`): its daily has no challenges at all, so that every score compares. Borrowed: that on six days of the seven. Rejected for the seventh: everybody has the same one, so it compares as well.
- **DCSS** (`tags` of the tournament's weekly combo; `game-type.h`, sprints): one odd thing a week that all share gives people something to talk about. Borrowed. Rejected: extra points for it.
- **Brogue CE** (`MainMenu.c`, variants): no calendar. Nothing taken.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`; wiki "Event"): the calendar brings a mood to every world and is told on the menu. Borrowed: told before going in. Rejected: things that can only be had that week.
- Outside the four, a daily game that dropped the modifiers that made a day hopeless (Slay the Spire) is why D3 exists.

## Risks / Trade-offs

- **Whoever only plays on Saturdays** never has a plain day. They have the other list, which has none.
- **The first Saturday of a beginner** can be hard. The daily opens after one finished run, and D3 keeps the harsh ones out.
- **A stamp got without having opened the list** shows in "Lo visto" only when the list opens; it is kept from the first moment. Landing opens it anyway.
