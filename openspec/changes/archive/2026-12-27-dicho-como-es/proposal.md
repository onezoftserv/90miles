## Why

Read in two windows and in runs drawn picture by picture (2026-12-23 and 2026-12-27). Six things were true of the game and said a little off, so that they read like faults:

- Lying in the family's bed at 22:57 the screen said "Te levantas a las 22:30". It meant tomorrow's 22:30, a whole day away, and read as half an hour ago.
- Whoever was already under the family's roof when the hurricane came told themselves "Pa' dentro, o pa'l hueco".
- A newcomer who landed with a friend standing beside them read "Llegaste. Los tuyos andan por esta isla." ("Your people are somewhere on this island").
- A long page of the notice row (how a way off works) left after 6 s, though the row's own count says it takes up to 8.5 s to read.
- With the hurricane two minutes away at night, the screen said "Fogatica y [R] to's: la noche vuela" under a goal that said to tie the raft down.
- By a stranger's wrecked raft the word beside Ánimo was "balsa rota", right over the window that says "Balsa 93/100": it was read as one's own raft broken.

## What Changes

- The bed says "Te levantas mañana a las 22:30" while the hour it means is tomorrow's, which it is until midnight.
- Whoever is already under a roof or down in a dry pit when the hurricane starts says that, for once, they are.
- The newcomer reads "Llegaste. Los tuyos andan por aquí.", true near and far.
- A page of the notice row stays 6 s, or as long as the row's own count says it takes to read.
- The wreck's word is what lies there: "chaleco vacío".
- The tip about sleeping is not shown while a hurricane is warned or blowing.
- News that waits behind a refusal is read before the next page of a hint, which used to take its place in the line, so that the news was never read. It waits 10 s at most and not 8, since a page may now last 8.5 s.
- No number of the game moves.

## Capabilities

### New Capabilities

### Modified Capabilities
- `survival-meters`: a new requirement beside "A day in the family's bed", "The hour a bed lets go".
- `ui-shell`: three new requirements, "The hurricane from under a roof", "A stranger's raft is not yours" and "No sleeping tip with a hurricane on its way".
- `inventory-hud`: "The notice row ranks its lines", how long news waits; "Pages wait their turn", how long a page is shown; its last rules stand apart as "What a page gives way to"; and a new requirement, "News before the next page", for the news that waits behind a refusal.

## Impact

- `game/scripts/world/rest_keeper.gd`, `game/scenes/ui/hurricane_watch.gd`, `game/scenes/ui/notice_pages.gd`, `game/scenes/ui/hud_notice.gd`, `game/scripts/world/hurricane_tuning.gd`.
- Texts: `hud_text.tres`, `hurricane_tuning.tres`, `voz_propia.tres`, `llegadas_tuning.tres`, `animo_auras.tres`.
- Tests: `test_dicho_como_es_solo.gd` and `test_el_sueno_que_paga.gd` (one player, offline), and four that pinned the old words or the old 6 s.
