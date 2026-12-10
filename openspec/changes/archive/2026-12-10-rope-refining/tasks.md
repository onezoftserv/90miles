# Tasks

Built on 2026-12-10 in the shared wave checkout. The calls are in proposal.md "Calls made without the owner".

## 1. Data

- [x] 1.1 `recipes/rope_twist.tres`, `rope_braid.tres`, `wood_split.tres`. Verified by `test_rope_refining.gd`, `test_content_validator.gd`, `test_crafting_content.gd`.

## 2. Crafting

- [x] 2.1 `Crafter._advance_station` charges a bench recipe's work cost per second and slows with no energy. Verified by `test_rope_refining.gd` (20 s and 10 energy; four times as long with none; a recipe with no cost unchanged; the blade's wear), `test_crafter.gd` and `test_crafting_solo.gd` unchanged.
- [x] 2.2 Scavenging stays faster: each rope recipe takes at least three times the slowest rope harvest and two units. Verified by `test_rope_refining.gd`.
- [x] 2.3 Re-pinned `test_craft_list.gd` (the bench's list now has five rows on the sandbar; dated comments).
- [x] 2.4 Run bot: `test_run_bot.gd` 5/5 on HEAD plus this wave's three changes (a private copy; the shared checkout fails it for other in-flight work with or without these changes).

## 3. Open

- [ ] 3.1 A ground version for the reefs, which have no bench.
- [ ] 3.2 Read SPD's alchemy once `reference/` is cloned and record it in design.md.
- [ ] 3.3 Show a recipe's energy cost in the craft list's detail lines.
- [ ] 3.4 Patch strips from a tire and a bailer from a jug, when those items exist; sources for rags and hardwood on the islands.
- [ ] 3.5 `docs/ITEMS.md` (rope and driftwood sources) and `TASKS.md` (lines handed to the lead).
