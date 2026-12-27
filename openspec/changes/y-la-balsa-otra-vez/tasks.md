Three pull requests (design D21), one a card: sections 1 to 3 with the tenant and what the three share, section 4 with the loan, section 5 with the bushes, and section 6 in each of them.

# The tenant

## 1. The order, and settled as they land

- [ ] 1.1 `RaftDeck.dealt(run_seed)` goes on saying whether and on which stop (`el-amarillo`, `hay-puesto`, `quien-da-mas` and `LoQueTrae` ask it); its card is now the first of the new `RaftDeck.order(run_seed) -> Array[StringName]`; `RaftDeck.comes(run_seed, built)` asks each card of that order whether the island has room (`fits(built)`) and answers the first. `fits` is pure for the clerk and the seller too: room is counted on the built island alone, and the people laid there later move his windows and never the card. The share 0.67 in `raft_holder_tuning.tres`; while a card is not built its roll is not in the list. `pin` takes a card and `hold_off` holds all of them off, as today. `_dealt_for` in `tests/manual/coop_full_run.gd`.
- [ ] 1.2 `RaftHolder.furnish`: the three cards are laid with the island, after `beach_raft` and before the first frame, on every peer, only when a raft was beached and `balsa:vino` was not set; the host sets it and holds the raft from the landing; a joiner lays nothing until the state comes. Their own wait (150 s, and 45 s after the first words) in the tuning. The shade along the raft's landward side by `GridTerrain.shade_by_structure`, for the bird and the bushes. The refusals and the rows of `lines.md`; `Objective.Step.HELD` with the new texts, and MEND not before it while the raft is out of reach; the row waits for the first words, and so do the landing's pages of the notice row.
- [ ] 1.3 What a player says: `CoopSession.show_call` with whoever came within 6 tiles first, three lines one after another, the first by each peer's book; `RecuerdosKeeper.met` with the card that came. `LoQueTrae` with the first of the order.
- [ ] 1.4 Count how many numbers a first trip draws (design D3: 192 on paper, 400 the limit) and write it there if it moved.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. The bird

- [ ] 2.1 `resources/creatures/boba.tres`: `AMBIENT`, no counters, no health, a field that keeps a record out of the album, the prizes and the points (or the one there is, if by then somebody made it); spawned by the holder on the deck's middle with `spawn_creature`. Moving her is `nest` and ARRIVE again; try it on a client first (nobody has run it). To go for good her `nest` is the nearest deep-water cell and she is freed as she gets there: LEAVE is not used, for ashore it always flies north. Her `facing` goes by the raft's side, and she has a circle in the dark (`docs/v2/art/boba.md`).
- [ ] 2.2 `NestPlace` on `TurtleNest`'s pattern: the same cell on every peer, clear of `IslandRoutes.nest_avoid`; it, the cells round it and the three gulls' go into `NpcKeeper.ways_take` before anybody is placed; the Ánimo as she sits down; a hold of 1 s, whichever of the four things is in hand or first in the bag, four frames and the near rim over her.
- [ ] 2.3 The gulls: `spawn_creature` with their own cells and not `Stir.call_out` (whose gulls never leave); `SwoopSteal.shoo` notes that it was told (a theft enters the same FLEE and is not one); the holder reads that note, counts one of its three that a blow killed as told too, and takes the told ones away. The words of the press on them.
- [ ] 2.4 The raft's prompt with both counts and the sides, by the same words as `alone_line`.
- [ ] 2.5 The drawings: the sheets, frames and tool rows of `docs/v2/art/boba.md` as they are (`boba.png`, `nido_boba.png`, `seagull_laugh.png`), with the files that name them (`data/boba_frames.tres`, `nido_boba_frames.tres`, `seagull_frames.tres`), the ids in the list of `tools/art/test_creatures.py`, the nest's line in `LOOSE` of `test_art_tracked.gd` and the credits, the gull's with its pack; and what the page says the code has to give; the honks and laughs there are; `test_monte.py`, `test_sound_bank`, the album's tests.
- [ ] 2.6 Import, smoke and GUT pass.

## 3. Words

- [ ] 3.1 `lines.md`, sections 2 and 4 to 8 of this card, both languages: `balsa.tres`, `hud_text.tres`, the libreta by `LibretaKeeper.note` at each door, the ending roles on `balsa:inquilino:<door>` in `resources/npcs/la_boba.tres` (roles only, as `el_ahogado.tres`), the card's marks, all but `dejada`, in `kept_flags` (`run_save_tuning.tres`), Ramón's line, the seller's call in `en_venta.gd`.
- [ ] 3.2 Import, smoke and GUT pass.

# The loan

## 4. Out there and back

- [ ] 4.1 `Raft.lent` in its state (`receive_state`): hidden, its work point, locker and stove off and its launch point kept for the shout, left out of `CreatureWorld.rafts()`, its lamp out (`light_keeper.gd`). One test goes over every reader of the table in the facts (`v2-specs/facts/m1-raft-lent-to-fishermen.md`, "The raft away from its site").
- [ ] 4.2 `Prestada.fits(built)` and its cell (11 to 13 from the site, 4 from land, all water on the way but the sand of the site's own beach, 17 tiles or less to a side and 9 or less up or down; then 9 to 11), pure. `RaftAfloatView`: the boat of `docs/v2/art/y-la-balsa-otra-vez.md` as its first table has it, turned to the side of the site: the raft's own frame with `RaftFittingsLook`, cut at one water line; the two people in `vara`, `sit` and, on the way in, `row`; the seats of whoever climbs on; the rod's three pictures by its clock; the bait, the bob, the foam, the lamp by night with its circle and its pool (drawing only: `glints()` in the group `night_glints`); the way in at 2.5 tiles/s; `site_arrow.gd` goes to the site until they have called and to it from then on.
- [ ] 4.3 The doors: the shout at the raft's own point (and `conch_horn` from `make_noise`), the swimmer's grab as `NeveraDerivaGrab` has it, a seated state of the body, sent with its `capture_code()`, for whoever is on it, and the 20 s of the bite; the time, the squall's warning or one that is there already; `storm_damage(12, 30)`; the fish by `spawn_pickup`, salted with `marea_roja`; `balseros_robados` asked before `balseros_ayudados`. The two are drawn from `mate_looks` less `mates()`, a woman and a man.
- [ ] 4.4 Their lines, their `NpcData` (names, voice, ending roles; no spawn rule), the card's marks in `kept_flags`, the libreta, Ramón, the seller's call. The umbrella is the clerk's. The sheets `vara` and `carnada` with their tool rows, `data/vara_frames.tres`, which names them, the rod's line in `LOOSE` of `test_art_tracked.gd`, the gesture `vara` of `gestures_venta.txt`, and `gestures` in the looks of the five `mate_looks`, as the page has them; their words hang 40 px over the boat's point, 62 with the awning on; the `License.txt` of the folders. Captures of the first sight by day and by night, with 0, 1 and 4 who climbed on, looked at one by one.
- [ ] 4.5 Import, smoke and GUT pass.

# The bushes

## 5. Up there and down

- [ ] 5.1 `EnSeco.fits(built)`: the line inland, 8 down to 4, the raft's ground (`IslandLayout.raft_ground`), for the side of its site, open and free of standing things there and on every step; people, finds and crates are laid around it (one more list for `NpcPlacement`, only while the card is on). Count again on 60 islands a pair how often it fits, and that a run without the card is the same piece by piece.
- [ ] 5.2 `Raft.settle()`: its place, work point, locker and stove worked out again as it moves; the side and the drop of its site used by `raft_bed.gd`, `Raft.length_from` and `RaftFittingsLook` while it is dry. It ends on `built.raft_site` and nowhere else.
- [ ] 5.3 `RaftPush` as `CrossingRopes` counts hands: who holds, who let go, the pace for one and for more, by hand or on rollers; the bodies that push are moved with it, on the host and in the client's prediction, and its point answers `walks_while_held`; no step while a mend job is open; the tiles made by hand counted, and their scrape once at the end; the mark by how the last tile was made.
- [ ] 5.4 The man (`BalseroMate`, `raft_holder_person.gd`): the farthest cell 10 to 16 steps away, the walk, the wait while somebody pushes, the push at a tile a second, the way off; his `NpcData`, roles and voice only.
- [ ] 5.5 The rollers (`rolos.png`), the trail (`rastro.png`), his look and its two parts: the sheets, the tool rows and the anchors of `docs/v2/art/y-la-balsa-otra-vez.md` as they are, `data/rolos_frames.tres` and `rastro_tiles.tres`, which name them, the two ids in the lists of `tools/art/test_companions.py` and `test_look_parts.gd`, and the `License.txt` of each folder. What the code has to give for them (the page's list): `RaftPush` tells the look how many px it has come, for the logs' frame, and each body its pose, `carry` while it moves and `work` while it does not, facing the raft, and which of the page's nine places its picture has (an offset of the look: the body stays where it is; the man's picture and shadow the same; behind the raft, z -3); the trail laid with the island on every peer, a flat piece a tile by the ground of that tile; the prompts of the raft up there 14 px under its work point, before the press too; its glint at night until it is on its site, with no light. Captures on each kind of island where it may lie, for a way to a side and for one up or down, looked at one by one. One sound of wood rolling; the words of this card and its marks in `kept_flags`.
- [ ] 5.6 Import, smoke and GUT pass.

# In each of the three

## 6. Tests, measure and documents

- [ ] 6.1 `test_y_la_balsa.gd` learns the order: 20,000 numbers, each card's share, the same twice, the first four trips without any; `fits` of each card on 60 islands a pair.
- [ ] 6.2 `test_y_la_balsa_otra_vez_solo.gd`, exactly 1 player, offline, through the shell: each door of the card; the raft used meanwhile, or not; asleep through it; a squall; caught on that beach and back; leaving another way, with and without a boat that tows, and finding it for sale; a run put down before and after a door; the libreta, the last page and Ramón.
- [ ] 6.3 `test_y_la_balsa_otra_vez_net.gd`: a client opens each door, a joiner half way, two hands that become one.
- [ ] 6.4 Captures looked at one by one: the first sight on every kind of island, by day and at night, in both sizes of letters.
- [ ] 6.5 The bot's option (design D19) and its rows: 40 numbers, careful and alone, each door against the same 40 with the deck held off; the novice and four for the wait. The table goes in the pull request and to the Duet chat with design D20.
- [ ] 6.6 The readers of texts, voices, looks, people and snapshots; `test_cada_cosa_a_mano_solo.gd` with the nest and the raft in the bushes.
- [ ] 6.7 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/BESTIARY.md`, `docs/CONTENT_MANIFEST.md`, `docs/v2/new-content.md`, `tasks/y-la-balsa-<card>.md`.
- [ ] 6.8 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
