# Tasks: a-la-brasa

Built on 2026-12-12 in its own checkout on top of `equipment`, after `todo-aparece` showed that the cooked fish, crab and turtle eggs had no source and that nothing read `cooks_into` outside the pot.

## 1. The sticks
- [x] 1.1 `Asador` (`game/scenes/structures/asador.gd`): `attach_to`, `sync_for`, `point_prompt`/`point_hold`/`prompt_target` for its `FoodPoint`, `advance`, `put_from`, `take`, `yield_id`, `yield_fresh`, `spill`, drawing
- [x] 1.2 `Fire` makes the sticks in `_ready` and `attach_sync` (with their synchronizer) and spills them when a fogatica goes
- [x] 1.3 `Caldero.sticks_busy`; the pot is set only over bare sticks
- [x] 1.4 `CraftingTuning.roast_slots` (3) and the HUD verbs `roast_put` "Asar:" / "Roast:" and `roast_take` "Quitar del fuego:" / "Take off the fire:"
- [x] 1.5 The sticks give way to the fire's own prompts with wood or a tool in hand

## 2. Tests
- [x] 2.1 `test_a_la_brasa.gd`: the data (every food that roasts has a cooked form with no poison that keeps at least as long), one fish, only while lit, raw back raw, one kind and three at most with a restart, half the spoilage undone, rotten stays rotten, spoiling on a cold fire, the pot and the sticks, wood and a tool reaching the fire, a fogatica's spill
- [x] 2.2 `test_a_la_brasa_solo.gd` (1 player, offline, on the sandbar with the HUD): the prompt, the press, the cook time, the take and a safe meal; fish on a dead fire wait for it to burn again
- [x] 2.3 `test_a_la_brasa_net.gd`: a client's press on the host's fire, the sticks on the client and a late joiner, the client's take
- [x] 2.4 `test_item_sources.gd`: a built fire makes every reachable raw food's roasted form reachable; the cooked fish, crab and turtle eggs leave the waits-on list

## 3. Docs and checks
- [x] 3.1 `docs/ITEMS.md` (roasting), `TASKS.md` (this change; `item-effects-runtime` loses its cooking part)
- [x] 3.2 Import clean, smoke 0 problems, the touched tests and the fire, pot, prompt and HUD tests

## 4. Follow-ups
- [ ] 4.1 Roasting on the raft's fogón on the beach (it has the pot only)
- [ ] 4.2 Pick-ups that keep their freshness (a fogatica's spill, the pot's spill)
- [x] 4.3 The run bot roasts what it catches once it lights fires (done by `la-pesca-del-bot`, 2026-12-14)
