Two pull requests, in this order. Nothing of v2 has to be in before them. The first (parts 1 to 3) is whole by itself: the place is told over the ending's own picture, the way an ending with no picture is told on the card. The second (part 4) draws the four.

## 1. What the number says

- [ ] 1.1 `Landfall` (`scripts/run/landfall.gd`), pure: `IDS`, `dealt(run_seed) -> Array[StringName]` (three different, left, ahead and right), from `IslandSeeds.rng_for` with a stage of its own; `scene_due(landed_before) -> int` (even 1, odd 2); `FLAG` (`donde:%s:%d`), `of(flags)` (the place and its scene, or none for a flag it does not know), `name_of(id)`, `lines(id, scene)`; `pin` and `hold_off` for tests, the last called in `tests/hooks/pre_run.gd`, so no pinned count of pages moves.
- [ ] 1.2 `Crossing._finish`: on the last crossing, not caught, on the host, with somebody of that crossing alive and no `donde:` flag yet, set it before the result is sent: the place ahead, and the scene due by the host's `landed_at_<id>`.
- [ ] 1.3 Import, smoke and GUT pass.

## 2. The pages

- [ ] 2.1 The four `landfall_*.tres` dialogues (kind ENDING; states `name`, `scene`, `one`, `two`) with every line of `lines.md`. A line with `slot = &"place"` in the four landing scenes: after `epilogue_pilote` in *Todos* and *El Niño*, after `vessel` in *Los que llegamos*, after `sand` in *Solo*.
- [ ] 2.2 `EndingScene.pages` fills the slot from two new arguments that default to no place; `RunSummary` keeps the place and which pages are its own; `fill` passes them. Every call of today stays as it is.
- [ ] 2.3 Import, smoke and GUT pass.

## 3. What is kept

- [ ] 3.1 `LifetimeCounts.of_run`: `landed_at_<id>`, from the summary's flags, when this peer lived. `RunPrize.Kind.PLACE`, made in `RecuerdosKeeper.close_run` before the counts are added, placed right after the ending's.
- [ ] 3.2 The line on "Finales" (`recuerdos_screen`), with all four known, in both languages, on Windows and at a finger's size on a phone; its rows come out of `log_rows`, and the list's own fitting does the rest.
- [ ] 3.3 `test_donde_caimos.gd`: 2,000 numbers (three different, each place ahead in 22 to 28 of 100); the scene due after 0, 1, 2 and 3 landings; the order of the pages in the four endings with and without loss, companions, the gull and each epilogue line; no old page missing; every text under 160 characters and, outside the quotation marks, with none of the words that address the player or say how many arrived.
- [ ] 3.4 `test_donde_caimos_solo.gd`, exactly 1 player, offline, through the shell: a landing with its pages; the same place a second and a third time; towed in; a raft that came apart; the prize the first time and not the second; *Devuelto* with none; the line on "Finales".
- [ ] 3.5 `test_donde_caimos_net.gd`, a host and two clients in two languages: the same pages; one who joins on the last crossing; two rafts; a raft that lands with nobody alive before one that brings somebody; a client that died and counts nothing.
- [ ] 3.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`. `tasks/donde-caimos.md`.

## 4. The pictures (the second pull request)

- [ ] 4.1 `EndingArtData.arrives` (bool, true in *Todos* and *El Niño*) and `EndingArtData.named(id)`. `LibretaEnding.play` takes the `EndingArtData` of the second picture and the page where it comes in, and builds it at the change, never before: one view, one picture alive at a time, and nothing left over when the card is skipped. The shade learns to come back up as well as down (`SHADE_S` each way); a scene that opens in the dark holds it at full until the place's first page. A press in the middle of a change included. Two lines the pictures cannot do without, before their files are copied: `EndingPropData.host` (StringName, empty by default: who a still shows, and what counts as a host in 4.3) and `flat.z_index = -1` in `EndingPicture.build` (a person's shadow is at -1, so over a lawn or a sidewalk that fills the view nobody would have one; it also gives their shadows to the people on the pier and the cutter's deck).
- [ ] 4.2 The four pictures, drawn already (`docs/v2/art/donde-caimos-golf.md`, `-marina.md`, `-ventanita.md`, `-perros.md`): copy each place's sheet and its `.tres` as they are, the two looks (`el_del_carrito`, `el_de_la_carpeta`) with their five parts and their entries in `companions.json`, the pages' rows into `structure_sheets.json`, the new ids into the lists of `tools/art/test_companions.py` and `test_look_parts.gd`, and the names into the `License.txt` of each folder. Everybody else is a still in their place's sheet. The lawn and the sidewalk are regions of their own, with no bunker, flag, footprint, shopfront or light painted in them: `otros-cuatro-sitios` lays them again. Looked at in the game at 2x with 1, 4 and 9 people, for each of the four endings, beside the pages' boards.
- [ ] 4.3 The tests of part 3 grow: the pictures and the page where they change in the four endings, the dark opening in *Solo* and *Los que llegamos*, the longest two lines over the picture in the lower half, every place whole.
- [ ] 4.4 Captures looked at one by one: the four places in both languages, at 1, 4 and 9 people, with large letters, on a phone; each change in ten frames.
- [ ] 4.5 `docs/GAME_DESIGN.md` (endings), `docs/v2/new-content.md` (built), `game/assets/CREDITS.md` (`art/endings/landfall_ventanita.png` in the row of the player's character parts: its page says whom it has from MetroCity).
- [ ] 4.6 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
