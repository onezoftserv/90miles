## 1. The dice

- [x] 1.1 `RunDice` (`scripts/run/run_dice.gd`: `seed_for`; `next(session, body, action) -> RandomNumberGenerator`, asked once an act, which counts that act once; `next_of_nobody(session, action) -> RandomNumberGenerator` likewise), typed, static, with the fallback of design D8. It asks the session's child `Travel` for `journey_index()` by name, never the class `IslandTravel`, which would load in a cycle; 1 when there is none.
- [x] 1.2 `RunRecord.rolls: Dictionary[String, int]` and `count_roll(key) -> int`, after the pattern of `count_launch`, but it returns which time this is, from 1; its row in `RunSnapshot.KEPT[RECORD]`.
- [x] 1.3 The six files that call `randf()`: `roll` first, then `RunDice`. `EffectApplier.rolled(effects, actor = null, thing = &"")` (five calls in tests pass one argument); `apply` and `apply_now`, which already have the actor, take `thing: StringName = &""` as a last argument and hand both on to `_apply_status` and `_dice()`. `item_user.gd` gives the item's id on both its lines, `set_piece_site.gd` and `concurso_keeper.gd` the piece's. And `scripts/net/suertes.gd`: the hand nobody chose is `RunDice.next(session, body, &"hand")`; the loser's line is only shown and goes on 3.4's list.
- [x] 1.4 The four with a seed of their own: `leccion_role`, `crossing_encounter` (from the crossing's own number, `SeaDice`), `lectura` (seat, not peer; only a RANDOM_ONE text asks dice. Its own count `_reads` goes: from the class, from `RunSnapshot.KEPT[&"Lectura"]`, from the move to another peer and from `PartySaveKeeper`), `chest` (its `rng` is null unless a test sets it, as `test_chest.gd` does).
- [ ] 1.5 Import, smoke and GUT pass.

## 2. Animals and seats

- [x] 2.1 `CreatureSpawner._dice_for`: the hour's own dice, the same generator for a rule's chance, count and places in one phase, made by the static `hour_stream(run_seed, layout_id, creature_id, rule_index, day, phase)`, which needs no session because the card of `la-serie` asks it; `_beach_spots` takes the dice it is given.
- [x] 2.2 `CreatureSpawner` begins with the run (`CoopSession.run_started`, or at once when the session is already in one).
- [x] 2.3 `CoopSession.bodies_by_seat()`; lightning, plane, drone, the scattered landing and the bird that picks a rider (`PerchRide.pick`) use it. `ArrivalScatter.pick` stops sorting and takes them in the order of `scatter`, which `IslandTravel` fills by seats.
- [ ] 2.4 Import, smoke and GUT pass.

## 3. Tests

- [x] 3.1 `test_la_misma_suerte.gd`: the hash (the same twice, every part of the key matters, 2,000 seeds land within 2 points of 0.5); two sessions with one number and different walking give the same crabs, sand flies and mosquitoes on the evenings of days 1 and 2; seats against made-up network ids.
- [x] 3.2 `test_la_misma_suerte_solo.gd`: exactly 1 player, offline, through the shell: ten casts, five lines, three bad cans and a snare's dawn in two runs of one number, the acts in another order in the second; the cast after going on with a kept run.
- [x] 3.3 `test_la_misma_suerte_net.gd`: a client casts, drops and comes back to the same seat and the next count; a lobby that waits 20 seconds leaves the sandbar's pick-ups where they were (number 18; the test also checks that a gull does see food there, or it proves nothing); five players, two of them in one seat.
- [x] 3.4 `test_nadie_tira_dados_por_su_cuenta.gd`: no `randf`, `randi`, `randomize`, `seed(`, `pick_random` or `shuffle` in `scripts/` and `scenes/` outside its list (drawing, sound, words that are only shown such as a crab's joke and the loading line, `RunDice`, `GameShell._roll_seed`), and no file that makes a `RandomNumberGenerator` without giving it a seed. Only the global `seed(` counts, not a method of that name (`CrossingStove.seed`). Each name on the list says why, and how many of its lines may roll, so a second one is seen. `weather_cycle.gd` is on it (a sky with no run number, in a dev scene), and so is `friend_door.gd` (which port a friend's door tries; it came in after the draft, whose list does not have it). GUT seeds the machine's dice before every test, so a test that only does something twice can hide a loose roll: it calls `seed()` with two different values first.
- [ ] 3.5 `test_run_bot.gd` keeps number 7 (27, the draft's, dies of thirst on today's main): it meets the first test's bands and keeps Papo ashore until he asks for water. Its two runs of one number get different `seed()`s before them, which is what proves this change. And the 41 tests that set `roll`.
- [ ] 3.6 Import, smoke and GUT pass.

## 4. Measure, documents and checks

- [ ] 4.1 The bots stop calling `seed()`. The careful and the novice bot, alone and with four, numbers 1 to 40, before and after, in the pull request; the sand flies' first evening goes with it to the Duet chat.
- [x] 4.2 `docs/GAME_DESIGN.md` (between runs), `docs/v2/daily-seeds-challenges.md` (built), `tasks/la-misma-suerte.md` (closes the v2 box "The rest of the same seed for the same run" and opens one: the landing's animals are nearly the same in every run).
- [ ] 4.3 Import twice, smoke, GUT, the Python tool suites, `openspec validate`.
