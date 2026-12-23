Three pull requests (design D19), one a passenger. After each, the deck deals those that are built.

# The man with the TV shows, and the second arrow

## 1. Two in a run

- [ ] 1.1 `PasajeroDeck.dealt(run_seed)` gives a list, of one or two: the first as today; and, with four files or more and the first passenger dealt to stop 2 or 4, a second one at the other of those two stops (none if `RaftDeck` deals that stop): the highest of those left in the same roll who may go there, somebody passed over at the first included. `PasajeroData.kept_from` (prints). Whoever asked for one (`PasajeroKeeper`, `LoQueTrae`, `AmarilloKeeper`, `VecinoPass`, `_dealt_for` in `coop_full_run.gd`) asks for the one of an island: `PasajeroDeck.at(run_seed, stop)`.
- [ ] 1.2 `VecinoPass`: no neighbour on the crossing out of island 2 when he is the person who waits there (`PasajeroData.neighbour`: `paquete`, `inspector`).
- [ ] 1.3 The greeting for whoever met him at sea, by the book's key for that neighbour, this run's meeting included.
- [ ] 1.4 Import, smoke and GUT pass.

## 2. The stack

- [ ] 2.1 `Bultos` (`scripts/crossing/bultos.gd`), a job of `CrossingPasajero` as the pig's is: what the paddles moved since it last stood straight (`CrossingSteer` says how much of a step was paddles and how much the way back to the line), a rock, a waterspout, a debris that is no mat, a swell that has passed; nothing before second 10; leaning, to which side, the seconds, how many are left, tied. The clock and the point by the pig's question (the one place of `hay-puesto` task 7.1) or, with one or two riders, `CrossingCourse.hits` within `hazard_lead_s`.
- [ ] 2.2 `BultosPoint`, `enabled` while it leans, priority 1; `usable_by` within 14 px, after an open leak, and not while a danger is called (a point that is not `enabled` drops a hold already begun, and this one goes on); 1 s, or 1.5 s with `rope`, `fishing_line` or `cloth` in hand, which takes one of it (the ask of `vecinos-de-mar`, `paquete`). `InteractPrompt.vessel_key` knows `BultosPoint`, so that its prompt goes under the rider, as the pig's; with him aboard `_deck_spot` starts the riders as with the pig.
- [ ] 2.3 The row's line, once a run, in the last place; the two prompts; the lines as its point opens, as it stands, is tied and loses one, by `call_shown`.
- [ ] 2.4 `pasajero_paquete.tres`, his words; the creak, its tier and its written word. His look and the stack are drawn: take the sheets, the look file and the tool rows of `docs/v2/art/un-pasito-al-fondo.md` as they are. That is, the entries of `docs/v2/art/painters/people_pasito.json` in `tools/art/companions.json` and their ids in the exact lists of `tools/art/test_companions.py` and `test_look_parts.gd`; `data/pasajero_paquete.tres` in `game/scenes/npc/looks/`; `gestures_pasito.txt` at the end of `tools/art/gestures.txt`; `sheets/bultos.png` and `bultos_flota.png` to `tools/art/fixes/structures/` with the page's rows in `tools/art/structure_sheets.json`, and `data/bultos_frames.tres`, which names and plays both, beside them in `game/assets/art/structures/`. The parts and the gestures of the exes and the inspector come with them, so that sections 5 and 7 only add their looks.
- [ ] 2.5 What the code has to give for them: `NpcLookData.gestures`, if no change before this one has added it; in `PasajeroKeeper` the place whose next cell out is free too, and the stack 18 px beyond him, drawn before him; in `crossing_pasajero_look.gd` the stack at (0, -4), or at (0, 8) with him in a boat's bow, its animation by bundles, side and tied, before him and before `Companions`; a bundle that falls, by `SeaThrows.splash` and then astern at `Crossing.beat_speed_px()`, as `felo-y-el-tareco` has it for its thing; in `CrossingHazards` the jets and the drops of the leaks at x ±8 at z −17 while the stack or the briefcase is aboard, the bow's mark left at −19; in `CrossingJobs` no bow offered while the stack or the briefcase is aboard (`_is_open` false for `Job.BOW`), because they cover its mark, the watch itself as it is; and, from a loss on, `callao_down`, `serio_down` and `mudo_down` in the place of whatever he would sit, stand and swim in, at the arrow, aboard, in the water and on the next beach. Test: the animation for each of 9 to 1 bundles in each state, that no state covers a paddle's point, that the drops of the four leaks it could hide are over it, that the row never names the bow with it aboard and does with nobody aboard, and his gesture after a loss, with the raft whole and with it broken.
- [ ] 2.6 His grade by bundles, his pay, the libreta, the last page, El amarillo's word.
- [ ] 2.7 Import, smoke and GUT pass.

## 3. Tests, measure and documents of the first

- [ ] 3.1 `test_un_pasito.gd`: 20,000 numbers with the files built and with two more made in the test (the shares of the spec, nobody on two islands in a row, nobody where the raft's something is, nobody where they are kept from, one more file moves nobody else); 500 plans with and without him, beat by beat; the stack by hand: 1.9 tiles and 2.1, to one side and back, 1.5 and let go and 1 more, the pull back, the Stream, a blow, a rock, a mat, a swell, second 5; tied, and then the paddle, a swell and a rock; a rock that would hit the raft where it is and not on its line; a rock called 0.5 s into a hold, which ends straight.
- [ ] 3.2 `test_un_pasito_solo.gd`, exactly 1 player, offline, through the shell: land, talk, turn, launch, lean, straighten, tie, lose three, land with each grade, read the libreta and the last page; a leak first; tied down in a squall; the raft broken; caught; put down and gone on with; the other heading; another passenger on island 4. The readers of texts, voices, people and looks with the new ones; a test holds the limits at the top of `lines.md`, in both languages, with the longest island name in each `%s`; `test_reirse_de_to.gd` with the lines for when somebody is missing and those with a word of its list (`lloraron`). `test_hay_puesto.gd` takes the new count and shares, and `tools/art/test_companions.py` its exact lists.
- [ ] 3.3 Over the net: a client straightens while the host paddles, two at once, the one who holds drops, a joiner with the stack leaning.
- [ ] 3.4 The bot straightens the stack as it scratches the pig (after a fin, before going back to the paddle), and ties it with a rope when it has more than the raft's next mend needs. 40 numbers, careful and novice, alone and with four, with him, with the pig and with nobody; how often it leans, with the table of design's Context beside it. To the Duet chat.
- [ ] 3.5 Captures looked at one by one, as `hay-puesto` 5.3, beside the boards of `docs/v2/art/un-pasito-al-fondo.md`; the same for the exes and for the inspector, each in their pull request.
- [ ] 3.6 `docs/GAME_DESIGN.md`, `docs/CHARACTERS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md`, `docs/v2/new-content.md`, `tasks/un-pasito-al-fondo.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The exes

## 4. Two where there was one

- [ ] 4.1 `PasajeroData.seats` (1, and 2 for them): the launch counts two, the prompt names them, `CrossingCompanionsLook` gives them the next two seats, both swim. `PasajeroKeeper` places the second beside the first (a `BalseroMate`, as the bride is, with a talk point on its own cell, an `Interactable` whose press opens the pair's one talk: `BalseroMate` has none), sits both back to back, withdraws both. She takes the first of the two seats. Where each is drawn, by "At the arrow" and "Aboard" of `docs/v2/art/un-pasito-al-fondo.md`: at the arrow 18 px apart in one row, with the line (`sheets/raya.png`) as a sprite of the ground between them, under the raft's site and the post, and none where the second cell is not the next one; aboard, the north corners when companions have the first seats. Who is "within 14 px" of one of them is measured from the seat, (±24, 3) or (±18, -5), and not from the drawing.
- [ ] 4.2 The panel with the name of whoever speaks: `lines.md` says who. The two who pay, the second line 3 s after the first.
- [ ] 4.3 Import, smoke and GUT pass.

## 5. The messages

- [ ] 5.1 `Recados` (`scripts/crossing/recados.gd`): the pig's moments (`PuercoPass.moments`, renamed for both, with how far apart and how many as arguments: 15 s and four); the eight from the first that the crossing's first rider has not heard, by their book, as the companions' lines at sea; said, taken, taken over from whoever paddles, given, answered, shouted; the seconds, by the same question as the pig's; who has it, by where the host has the riders. No point.
- [ ] 5.2 The rider's line as a bubble over them on every peer, in each one's language; the paper over whoever has it; the row's line, once a run. The paper (`sheets/recado.png`) is drawn in the HUD layer, as `ChangeFloats` is, or neither the night nor the fog lets it be seen: over a seat or over the top of a rider's head or name tag, its nose to whoever it is for, and beside the hat of an ex who sits out at the north and not on it, by "The message" of `docs/v2/art/un-pasito-al-fondo.md`. Test: with her, over the rider and gone, the side its nose points to from each place of the deck, and in a boat with two companions its place for a rider 12 and 26 px from the middle, on each side.
- [ ] 5.3 `pasajero_ex.tres`, their words. The two looks are drawn: `data/pasajero_la_ex.tres` and `pasajero_el_ex.tres` as they are, and `sheets/raya.png` and `recado.png` with their rows and with `data/los_ex_frames.tres`, which names and plays both, beside them. Both play on one clock: `espalda` and `brazos` at the arrow, `aparte` in the seat, and `oye` from when one is told until their answer is no longer up; never while they shout.
- [ ] 5.4 Their grade by quarrels, their pay (the cooler `nevera`, closed and empty), the libreta, the last page, El amarillo's word.
- [ ] 5.5 Import, smoke and GUT pass.

## 6. Tests, measure and documents of the second

- [ ] 6.1 In `test_un_pasito.gd`: 1,000 plans with 1 and 4 riders, the moments; the eight in turns and none twice on a crossing; taken and given at the paddles and from both pairs of seats.
- [ ] 6.2 In `test_un_pasito_solo.gd`: talked to from his cell and from hers, carried across, not before 3 s, carried by paddling, nobody took it, a rock meanwhile, tied down with it, fallen in with it, the raft broken with one out, each grade, two companions aboard, three companions aboard. The readers of texts and the tests of 3.2 with their lines, and `test_cada_cosa_a_mano_solo.gd` with their two cells.
- [ ] 6.3 Over the net: a client carries, two reach for it, the one at the paddle has it and an idle one takes it over, the one who carries drops and comes back, a joiner, two languages.
- [ ] 6.4 The bot carries one when nothing is called. The same 40 numbers. Two people play it, alone and as a pair, and are asked whether they saw the paper before the row said it.
- [ ] 6.5 The documents of 3.6 and `tasks/un-pasito-al-fondo-2.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.

# The inspector

## 7. State property

- [ ] 7.1 A ticket for each piece taken from the deck (`Crossing` says who took which beat; the bale, the bottle and whoever is helped are other kinds; none while a danger is called, by the pig's question), and the word when one that would have been a ticket was within 24 px of a rider and went by.
- [ ] 7.2 `MaletinPoint` at (0, -12), open while nothing is called and nobody has looked, `usable_by` within 9 px as `RopePoint` does and only with the rider's point at or above the briefcase's foot (y -8 or less from the deck's centre; always so with him in a boat's bow, where the foot is at (0, 0)), or their own body hides the lobster; priority 0; 1.5 s; the tickets gone. `InteractPrompt.vessel_key` knows it, and with him aboard `_deck_spot` starts the riders as with the pig, or they stand on it.
- [ ] 7.3 `pasajero_civil.tres`, his words, the scratching and its written word. His look and the briefcase are drawn: `data/pasajero_civil.tres` and `sheets/maletin.png` with its row and with `data/maletin_frames.tres` beside it, as they are. What the code has to give, by "The briefcase" of `docs/v2/art/un-pasito-al-fondo.md`: its cell (closed; jumping twice each time it scratches; feelers while somebody holds; the lobster for 3 s; open and empty on the next beach from when he says his line, however the trip went, and closed there if somebody is missing); at the arrow 15 px beyond him, jumping with the second frame of `abraza_down`; aboard at (0, -8), or at (0, 0) with him in a boat's bow, under every rider but the one who stands behind it. Test: the animation for each moment.
- [ ] 7.4 His grade, `:miro` in the result when somebody looked, his pay, the libreta's four, the last page, El amarillo's word.
- [ ] 7.5 Import, smoke and GUT pass.

## 8. Tests, measure and documents of the third

- [ ] 8.1 In `test_un_pasito.gd`: the shares with the six files that ship.
- [ ] 8.2 In `test_un_pasito_solo.gd`: the briefcase from behind it and from in front of it, walking up the middle and from each start; nothing taken; one; three and then looked; looked and then three; a full bag that lets a piece go by; the lashing at the bow with a squall called; a lookout who stands there; a castaway pulled in, and one who drifts by without a word of his; the bale; a plank; a coconut taken with a rock called; paid on Ramón's reef with Garrido there, bribed and not. The readers of texts and the tests of 3.2 with his lines.
- [ ] 8.3 Over the net: two take a piece each, one looks, a joiner.
- [ ] 8.4 The bot with him three ways (takes nothing, takes all, looks first): 40 numbers each, careful, alone and with four, and what each way lands with on the next beach. If one way is best on nine seas of ten, the mangoes change first. To the Duet chat.
- [ ] 8.5 The documents of 3.6 and `tasks/un-pasito-al-fondo-3.md`; import twice, smoke, GUT, the Python tool suites, `openspec validate`.
