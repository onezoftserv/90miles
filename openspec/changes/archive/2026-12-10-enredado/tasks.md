# Tasks

Built on 2026-12-10 in the shared wave-2 checkout, without owner answers (calls in proposal.md). Depends on `salpreso` (`FoodTuning`, `FoodSpots`).

## 1. Data

- [x] 1.1 `FoodTuning`'s net numbers in `food_tuning.tres`; `items/net_tangled.tres` (icon `net_tangled.png`, drawn by hand). Verified by `test_enredado.gd`, `test_content_validator.gd`, `test_item_icons.gd` (its two icons pass).
- [x] 1.2 `hud_text.tres`: "Tirar", "Tirarles", "Desenredar" and "la atarraya".

## 2. The net

- [x] 2.1 `HandWork` on every player's `Crafter`; `GroundCraft` yields to it. Cast, throw, untangle, a net torn through. Verified by `test_enredado.gd` (1 player, offline, on a reef with no bench), `test_fire_anywhere_solo.gd`.
- [x] 2.2 `Creature.tangled_s` / `tangled`, `NetOver`. Verified by `test_enredado.gd`, `test_food_net.gd` (the client sees it), `test_night_raid.gd`, `test_night_thief.gd`, `test_creature_spawner.gd` green.
- [x] 2.3 The washed-up net (`FoodSpots`). Verified by `test_salpreso.gd` (the reef's pick-ups), `test_run_bot.gd` 5/5.

## 3. Documents

- [x] 3.1 `docs/ITEMS.md` "Food that keeps".
- [ ] 3.2 The full suite on the merged branch (the lead runs it).

## 4. After playing (owner)

- [ ] 4.1 Is 8 s enough solo? Is 1.25 fish a cast too much?
- [ ] 4.2 Read the roguelikes' net and web code in `reference/` and record it in design.md.
- [ ] 4.3 A throw sound and a cast splash (no cue is played today).
