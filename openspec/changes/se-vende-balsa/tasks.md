## 1. What was left

- [ ] 1.1 `BalsaDejadaKeeper` (`scripts/crossing/balsa_dejada_keeper.gd`), a child of `IslandTravel` attached in `GameShell` beside `BotellaKeeper`: what was left (integrity, fittings, with whom), the island where it is for sale (index and layout id), his cell and the raft's cell or none, what is owed, whether he called out, whether he was talked to, whether it was sold. Told to joiners on `join_state_sent`, bounds on every message, its row in `RunSnapshot.KEPT` and `LEFT`.
- [ ] 1.2 `IslandTravel.travel` hands it the standing `Raft`, unless `_tow_raft` has just brought it, before the peers are told and before `landing_due`, and it clears `balsa:segunda:pago` and `balsa:segunda:pasa`; never `_relocate`. The wear of the landing is the crossing's own function.
- [ ] 1.3 At `island_loaded`: on the island it waits for, off the secret cay, when no raft was beached and it was not sold.
- [ ] 1.4 A kept run: whether this stay's raft was paid for, and the integrity of the raft that stands now, under keys of their own in `RunSaveKeeper._shared_cost` and `RunSave._shared_worst`, optional in an older save, handed to the keeper before `land_again`; the raft is laid on its place no sounder than it was sold, or none when none stood. `balsa:segunda:pago` in `kept_flags`.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The man and the sale

- [ ] 2.1 `balsa_en_venta.tscn`: the man, the sign and the raft on its side, cells from `NpcPlacement.free_cells` less the four lists that `BalserosKeeper._pitch` uses, the heading post, the crates and the box, by the table "Where the four stand" of `docs/v2/art/se-vende-balsa.md` (the raft's two cells a row under his and to the west first, then to the east, then on his own row); his call and his lines by `show_call`, his walk off. The chain when it was left with the clerk.
- [ ] 2.2 The sale through `EnVenta` and `VentaPanel` with no question, the raft's integrity under his words, the row dimmed while the island's raft is built.
- [ ] 2.3 `VesselLay` learns to lay a raft as it was: deposits back on the sand, its integrity, then `refit` (also with no fittings), which sends both.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Words, memory and looks

- [ ] 3.1 `lines.md` whole, in both languages; the libreta's two lines, the one for `pasa` on the island right after by the peers that rode (`travel.landed_results`); the last page's two and their order over `dejada`; Ramón's among his `noticias`.
- [ ] 3.2 The raft on its side with its chain, and the sign up and folded: the sheets, the tool rows and the anchors of `docs/v2/art/se-vende-balsa.md` as they are, `data/balsa_en_venta_frames.tres`, the lines of `data/cartel_venta.txt` in `structure_art.tres`, and the `License.txt` of the two folders. What the code has to give for them (the page's list): his words 30 px over his place and his prompt's top edge 30 px under it, by the field that `y-la-balsa` 3.7 gives speakers and targets; the raft a `Sprite2D` with the chain as its child, two solid cells and `SeeThrough.over` with `foot_px` 0; the folded sign as `BalseroMate.walk`'s icon; the lamp of `el-amarillo` with this page's circle, drawing only; a sign look `cartel_venta`. Captures on each kind of island, by day and by night, with 1, 4 and 9, in both sizes of letters, looked at one by one.
- [ ] 3.3 Import, smoke and GUT pass.

## 4. Tests

- [ ] 4.1 `test_se_vende_balsa_solo.gd`, exactly 1 player, offline, through the shell: left by the almendrón, by a swim, in a boat while the clerk had it and in a boat that broke; in tow, nobody; caught and released, nobody; sent back and here again; half built; the secret cay between; bought in one go and in three; planks in the site; the last bar's kit; an own raft built first; left with the clerk and with the seller; left twice in one run; put down before paying, after a part, after all of it, and at sea with it.
- [ ] 4.2 `test_se_vende_balsa_net.gd`: a host and a client chip in; two at once; a client reads the same integrity as the host before and after; a joiner; a split party that lands with a raft.
- [ ] 4.3 `test_y_la_balsa.gd`'s place-to-press test with him in it; the readers of texts; `test_la_pausa_larga`.
- [ ] 4.4 Import, smoke and GUT pass.

## 5. Documents and checks

- [ ] 5.1 The number of design D5 to the Duet chat and in the pull request.
- [ ] 5.2 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md` (built), `tasks/se-vende-balsa.md`.
- [ ] 5.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
