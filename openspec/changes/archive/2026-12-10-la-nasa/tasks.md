# Tasks

Built on 2026-12-10 in the shared wave-2 checkout, without owner answers (calls in proposal.md). Depends on `salpreso` (in-hand ground recipes, `FoodTuning`, `FoodPoint`).

## 1. Data

- [x] 1.1 `recipes/nasa.tres`; `NasaRow`; `FoodTuning.nasa_*` and six rows in `food_tuning.tres`. Verified by `test_la_nasa.gd`, `test_content_validator.gd`.
- [x] 1.2 `hud_text.tres`: "Cebar la nasa con", "Sacar de la nasa:", "Quitarle la carnada:".

## 2. The trap

- [x] 2.1 `Nasa`: set with the rope in hand on a reef with no bench, baited from the hand, the bait a pick-up the thieves' world lists, robbed, settled at dawn, emptied, baited again. Verified by `test_la_nasa.gd` (1 player, offline).
- [x] 2.2 State on the client. Verified by `test_food_net.gd`.
- [x] 2.3 `test_night_thief.gd`, `test_night_raid.gd`, `test_raid_director.gd` unchanged and green.

## 3. Documents

- [x] 3.1 `docs/ITEMS.md` "Food that keeps".
- [ ] 3.2 The full suite on the merged branch (the lead runs it).

## 4. After playing (owner)

- [ ] 4.1 Is a rope too dear? Does a night thief actually find a trap often enough to feel like a gamble?
- [ ] 4.2 Read the roguelikes' trap code in `reference/` and record it in design.md.
- [ ] 4.3 A raid test with a real crab walking to a baited trap on a generated reef.
