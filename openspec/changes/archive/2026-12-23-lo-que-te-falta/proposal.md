## Why

A practised player's nine runs (second look at what a player sees between runs, 2026-12-23): fourteen of eighteen cays seen, one way off of fifteen ever used, nobody met. The game knew all of it and said almost none:

- "Maneras de salir: 1 de 15" is the best reason there is to play again, and it stands under eighteen rows of cays on the "Lo visto" page. Nothing on the screen says that it is there.
- Six of the fourteen ways off still to use read the same sentence: "En el cayo del arrecife hay otra manera de salir."
- A new cay says "Van 13 de 18". A new person said only that they would remember you. A player who lands alone eight times never learns that there are two dozen people out there.
- By the fifth run both arms of a fork are names the player knows, so the only choice of the way stops mattering. All that is left to see stands on those arms, and the arrow does not say so.

## What Changes

- **The three totals stand under the page**, always in view: "Cayos: 14 de 18 · Maneras de salir, más abajo: 1 de 15 · Gente conocida: 7 de 25".
- **Each way off still to use says what to look for**, after the cay it leaves from: "Pegada a la orilla se enredó una que anda con la casa arriba. Suéltala, dale pescao y te carga a ti también." Never its name. A cay where it does not always stand says "hay veces que aparece".
- **Meeting somebody says how many there are to meet**: "Llevas 7 de 25. Se van a acordar de ti, pa' bien o pa' mal."
- **The counts of cays, ways off and people change their words** every third of the way: "Van 13 de 18. Los que faltan se 'tán escondiendo de ti.", where every run ended on "Y todavía queda mar por ver."
- **At a fork, a page of its own** after the line that names the cays: "En el cayo del faro hay veces que encuentras otra cosa, y no la has visto." Only for a cay the player has stood on, and again when they turn the arrow to it.

## Impact

- Specs: `ui-shell` "The page of what has been seen", `endings-progression` "What has been seen", `journey` (one new requirement).
- Code: `lo_visto.gd`, `lo_visto_page.gd`, `run_prize.gd`, `recuerdos_keeper.gd`, `rumbo_words.gd`; text in fourteen files of `resources/routes/`.
- What an island rolls does not change, nothing is sent between players, and the profile gains no field.
