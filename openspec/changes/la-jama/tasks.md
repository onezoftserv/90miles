# Tasks: la-jama

## 1. Data

- [x] 1.1 `CompanionData`: `start_hunger` (100), `starved_health_per_s` (0.1), `fed_full_at` (90); `consumption_mult` read: `marisol.tres` 1.25, `tomas.tres` 0.75.
- [x] 1.2 `companion_badge_tuning.tres`: `hunger_need_at` 30, `hunger_color` (the Hambre ramp's base, #d9a066), the word `food` ("Tiene hambre", "Hungry"); `hud_text.tres`: `companion_feed` ("Darle de comer a %s", "Feed %s").
- [x] 1.3 The eight talk files: `hungry` (2), `fed` (2), `food_full` (1), `food_refused` (1), Spanish and English, softened where they swear.

## 2. The meter and the hold

- [x] 2.1 `CompanionState.hunger` (contract key `hunger`, clamped; full when missing; `starting` from the block); `CompanionBody` syncs and answers it.
- [x] 2.2 `CompanionVitals`: the drain by the share of a ration, starving (health, no healing), `food_gain` and `harmful_food`; the keeper's `_feed` turns food down (full, spoiled, an unknown plant, harmful food).
- [x] 2.3 `CompanionNeed.Kind.FOOD` after water, before hurt; the badge's hunger bar beside the thirst bar.
- [x] 2.4 `CompanionKeeper`: the feed prompt (after the cure, the pill and the flask), the hold on the host (one from the held slot, the gain, `fed`), the refusals' lines, the `hungry` call when the line is crossed, a talk while hungry.

## 3. Tests and checks

- [x] 3.1 `test_la_jama.gd`: the meter by the share of a ration, starving, the food rules, the need's order, the contract key, the badge's bar, every companion's lines.
- [x] 3.2 `test_la_jama_solo.gd` (exactly 1 player, offline, through the real shell): a companion grows hungry, calls out once, its badge says so; a cooked fish feeds it; raw fish and a full belly are turned down.
- [x] 3.3 `test_la_jama_net.gd`: a client sees the hunger on its badge and feeds through the host.
- [x] 3.4 Companion suites that compare whole states follow the new key; `openspec validate la-jama`; import twice with no ERROR; smoke 0 problems; the related suites. Done 2026-12-13: valid, import clean, smoke 0; 41 companion, dialogue and HUD files (212 tests) pass with no change, `test_alfredo_net` aside (its plant check needed the identify keeper's crossing fix re-pin, done in PR #236); the new files 13 tests.
- [x] 3.5 Docs: GAME_DESIGN (companions eat), CHARACTERS (Marisol and Tomás's shares), TASKS.md.
