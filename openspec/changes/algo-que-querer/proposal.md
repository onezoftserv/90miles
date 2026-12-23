## Why

The same second look (2026-12-23) read the line that says what to try next over two careers, of seven and nine runs. It is now always in view (`siempre-a-la-vista`), and too often it asked for something nobody wants:

- Players who had landed were told to get themselves caught by the coast guard, to land with somebody missing, and to fall down and get up. A goal that asks for a loss is a joke once and a reason to close the game the second time.
- What is named is picked by the number of runs over a list that gets shorter as things are won. So every win makes the turn jump: in one career, winning *Pedazo de mapa* put off *Pelota firmada* until after run 13, and winning the feather put off the empty chair on the storm cay, the best ending there is, until after run 18, if nothing else was won.
- Nobody the player has just met is mentioned. Yusnavy was named after run 3, to a player who had no idea who that was; they met him in run 7, and that page spoke of something else.
- "En el cayo del arrecife hay otra manera de salir" sends a player back for something that stands there in some runs only. When it is not there, the game has told them it was.
- Seven oficios is the most different thing the game has to offer on a second run, and after a landing no page says so. The bot's careers, and a person's, stay with the one they began with: eight landings of eight as a Pescador.

## What Changes

- **Turns, not a count of runs.** What is in turn is kept in the profile and moves by one each run; what is won on the way skips nobody. While something begun is named ("2 de 3"), the turn waits.
- **What asks for a loss comes last**: the endings *Devuelto* and *Los que llegamos*, and once the player has landed the medal for getting up after a fall and the galleguito's feather. They are named only when nothing else is left. Before a first landing the medal is still named, because there it is good news.
- **Somebody met comes first**, for three runs from the one that met them: Yusnavy's ball and Yunior's ending count as half way there.
- **A way off that comes and goes says so**: "hay veces que aparece otra manera de salir". The ones that always stand are named first.
- **Another oficio.** After a landing, "Para el próximo viaje" has a line about an oficio that has never landed and what it can do, another each run, and "Tu oficio" opens on it. If the one set out with is such a one: "Ese todavía no ha visto la Yuma."
- Three hints say how, not only what: who Yusnavy is and on which cay, that the people for *Todos* are found on the cays, that *Los que llegamos* is for friends with nobody from the cays, or with them when somebody is missing.
- **The libreta's heading** over the same goal said "Pa' ganarte esta vez", also when the run could not give it: land alone, said to a party, or a way off a cay left behind. It is the goal of the title, for this run or a later one, so it now reads "Lo que hay pa' ganar".

## Impact

- Specs: `endings-progression` "The closest thing to win", "What the next run sets out with"; `ui-shell` "The libreta says what can be won in this run".
- Code: `recuerdos.gd`, `finales.gd`, `lo_visto.gd`, `sight.gd`, `recuerdos_keeper.gd`, `summary_screen.gd`; data: `BackgroundData.dare_es/en`, `KeepsakeData.comes_unasked`.
- The profile gains two fields (`goal`, `goal_run`); a profile without them starts at the first thing left. Nothing is sent between players. No difficulty number changes.
