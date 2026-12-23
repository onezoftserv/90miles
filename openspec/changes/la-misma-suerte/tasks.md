## 1. The dice

- [ ] 1.1 `RunDice` (`seed_for`; `next(session, body, action) -> RandomNumberGenerator`, asked once an act, which counts that act once; `next_of_nobody(session, action) -> RandomNumberGenerator` likewise), typed, static, with the fallback of design D8.
- [ ] 1.2 `RunRecord.rolls: Dictionary[String, int]` and `count_roll(key) -> int`, after the pattern of `count_launch`; its row in `RunSnapshot.KEPT[RECORD]`.
- [ ] 1.3 The six files that call `randf()`: `roll` first, then `RunDice`. `EffectApplier.rolled(effects, actor, thing)`; `apply` and `apply_now`, which already have the actor, take `thing: StringName = &""` as a last argument and hand both on to `_apply_status` and `_dice()`. `item_user.gd` gives the item's id on both its lines, `set_piece_site.gd` and `concurso_keeper.gd` the piece's.
- [ ] 1.4 The four with a seed of their own: `leccion_role`, `crossing_encounter` (from the crossing's own number, `SeaDice`), `lectura` (seat, not peer), `chest`.
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Animals and seats

- [ ] 2.1 `CreatureSpawner._dice_for`: the hour's own dice, the same generator for a rule's chance, count and places in one phase; `_beach_spots` takes the dice it is given.
- [ ] 2.2 `CreatureSpawner` begins with the run (`CoopSession.run_started`, or at once when the session is already in one).
- [ ] 2.3 `CoopSession.bodies_by_seat()`; lightning, plane, drone and the scattered landing use it.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests

- [ ] 3.1 `test_la_misma_suerte.gd`: the hash (the same twice, every part of the key matters, 2,000 seeds land within 2 points of 0.5); two sessions with one number and different walking give the same crabs, sand flies and mosquitoes on the evenings of days 1 and 2; seats against made-up network ids.
- [ ] 3.2 `test_la_misma_suerte_solo.gd`: exactly 1 player, offline, through the shell: ten casts, five lines, three bad cans and a snare's dawn in two runs of one number, the acts in another order in the second; the cast after going on with a kept run.
- [ ] 3.3 `test_la_misma_suerte_net.gd`: a client casts, drops and comes back to the same seat and the next count; a lobby that waits 20 seconds leaves the sandbar's pick-ups where they were.
- [ ] 3.4 `test_nadie_tira_dados_por_su_cuenta.gd`: no `randf`, `randi`, `randomize`, `seed(`, `pick_random` or `shuffle` in `scripts/` and `scenes/` outside its list (drawing, sound, words that are only shown such as a crab's joke and the loading line, `RunDice`, `GameShell._roll_seed`), and no file that makes a `RandomNumberGenerator` without giving it a seed. Only the global `seed(` counts, not a method of that name (`CrossingStove.seed`). Each name on the list says why.
- [ ] 3.5 `test_run_bot.gd` (its number is chosen by hand) and the 32 tests that set `roll`.
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Measure, documents and checks

- [ ] 4.1 The bots stop calling `seed()`. The careful and the novice bot, alone and with four, numbers 1 to 40, before and after, in the pull request; the sand flies' first evening goes with it to the Duet chat.
- [ ] 4.2 `docs/GAME_DESIGN.md` (between runs), `docs/v2/daily-seeds-challenges.md` (built), `tasks/la-misma-suerte.md` (opens one box: the landing's animals are nearly the same in every run).
- [ ] 4.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
