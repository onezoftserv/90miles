## 1. Data

- [x] 1.1 Add `UseAction.DEAL` to `scripts/data/item_use_data.gd` and its verb («Jugar», "Play") to `resources/hud_text.tres`.
- [x] 1.2 Add `resources/items/dominoes.tres` ("Dominó": oddity, weight 1, `spawn_weight` 0, one *Jugar* use: DEAL, 2 s, never spent, DAY_PHASE_IS NIGHT and LIT_FIRE_NEARBY 2 tiles, no effects; description in Spanish and English).
- [x] 1.3 Add `resources/set_pieces/dominoes_night.tres` ("La noche del dominó": text in Spanish and English, any family, `min_island` 2, `chance` 0.2, once a run, `placement` ANY_LAND (the keeper lays it by the raft site), contents the dominoes).
- [x] 1.4 Add `scripts/world/domino_tuning.gd` (no defaults) and `resources/domino_tuning.tres` (piece `dominoes_night`, item `dominoes`, flag `set_piece:dominoes_night:laid`, camp 2 to 4 steps, table 3 tiles, four seats, companion 5 tiles from the deal, feast 12 tiles).
- [x] 1.5 Add the table's lines to `resources/hud_text.tres` (the rest notes, the overlay's title, count and get-up line, the day refusal, the two feast lines) and `table_mark_text` to `RestTuning` and `resources/rest_tuning.tres`.

## 2. The use

- [x] 2.1 `CoopSession.dealt(player)`; `ItemUser.use` turns a DEAL use into it and spends nothing (`ItemUser.deals`).
- [x] 2.2 `InventoryStrip.refusal_line`: a DEAL use refused by its night condition says «El dominó es pa' la noche, al lado de la candela.»

## 3. The table on the rest

- [x] 3.1 `RestKeeper.State.DOMINO` (4) and `PlayerBody.REST_TABLE` (4, by value); the notes of the table (busy, wet, threat, thirst, nobody, sat, broken, dark, played, short).
- [x] 3.2 Host: `sit_at_table(peers)`; `break_table(note)` (everyone at the table up at once, each told, guarded against itself); the waking rules for a seated player (own intent, a hit, thirst, no lit fire within 5 tiles, a threat) end the game for the whole table; `_played_s` counted apart from sleep; `_sleepers` counts the table.
- [x] 3.3 Host, dawn: the game ends before the sleepers are paid; nobody at the table gets the night's energy; `table_ended(peers, full)` with `full` for a game of at least `full_night_s`; TABLE_PLAYED or TABLE_SHORT told.
- [x] 3.4 Every peer: `apply_rest` accepts DOMINO; the table's mark; the overlay's title, count and get-up line with no fade, the short line kept under them (`RestOverlay.show_resting(..., eyes_open)`); a press asks to get up.

## 4. The keeper

- [x] 4.1 `scripts/world/domino_night.gd` (`DominoNight`): `furnish(session)` on every island and every peer (a session child named `DominoNight`, wherever the box was carried); host, from the island's `place_pickups`: `lay_box` when the piece's roll holds there (never the last island nor off the graph), 2 to 4 walking steps from the raft site on open land, on its own dice, on a cell no pick-up lies on, and the run flag, unless the flag is already set.
- [x] 4.2 Host: `CoopSession.dealt`: the refusals in order; who sits (players within 3 tiles, able, awake, still, on land, with thirst, nearest first, four seats); the companion when no player sits; the deal point.
- [x] 4.3 Host: the companion partner watched each step (dead, frightened, fled, off the island, over 5 tiles from the deal point) breaks the game.
- [x] 4.4 Host, `table_ended` with a full game: Ánimo to its ceiling for the players at the table; the feast within 12 tiles of the deal point (loose food pick-ups whole, food stacks on open bundles, `JabaAbierta` joining `open_bundles`); the feast line on every peer by RPC (`receive_feast`), or the bare line.
- [x] 4.5 `scenes/levels/sandbar_island.gd` furnishes it on every island and lays the box from `place_pickups` (never off the graph).
- [x] 4.6 `tests/helpers/run_bot.gd` notes the run's box from the run flag (the bot never deals).

## 5. Art

- [x] 5.1 Hand-draw `tools/art/fixes/items/dominoes.png` (16×16, master palette, black outline), add it to `tools/art/item_icons.json` (141 icons) and build it into `game/assets/art/items/`; licence blocks in both `License.txt`; the icon counts in the Python and GUT art tests.

## 6. Tests

- [x] 6.1 `test_el_domino.gd`: the data loads; the roll rate over 2,000 seeds, never at seed 0, never on islands 1 or 6; the box laid by the raft site with the flag, and none when the flag is set; nothing of the island moves; the deal's refusals in order; who sits (distance, stillness, resting, four seats, nearest first); the pace with the table; each waking ends the game for the table with its line; a full game's dawn (Ánimo to the ceiling, luto kept, no night's energy even after sleeping); a short game; the feast (loose food and open bundles within 12 tiles; sealed bundles, carried food and food beyond 12 tiles kept); a broken game takes nothing.
- [x] 6.2 `test_el_domino_solo.gd`: 1 player, offline: the use refused by day with its line; no partner refused; a full night with a companion through the shell (pace 6, Ánimo 100 at dawn, the crabs' line); the companion straying breaks the game; the fire dying breaks it.
- [x] 6.3 `test_el_domino_net.gd`: host and client: a client's deal seats both on both peers with the mark and the overlay; a client's press breaks the game for both with the lines; a joiner gets the table; the feast takes the fish on both peers and both read it.

## 7. Docs and checks

- [x] 7.1 `docs/ISLANDS.md` (row 12 and its bullet: built as), `docs/ITEMS.md` (the dominoes' row), `docs/CONTENT_MANIFEST.md` (`dominoes`, `dominoes_night`), `TASKS.md`.
- [x] 7.2 Import twice, smoke, the touched tests, then the whole GUT suite and the four Python tool suites.
- [x] 7.3 Bands: shipped journey, main against the change on the same seeds (careful 1 to 20, four players 1 to 10), with the runs that met a box listed; record them in D10.
