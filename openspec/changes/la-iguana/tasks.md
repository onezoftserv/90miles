# Tasks: la-iguana

## 1. Data

- [ ] 1.1 `CreatureData`: `look_round_s`, `rear_sight_factor`, `midday_factor`, `notices_crouching` (defaults keep the hutía), documented
- [ ] 1.2 `resources/creatures/iguana.tres` (D4 numbers, catch counter, prompt, tool kind, loot, sounds reused, codex and album text es/en)
- [ ] 1.3 `resources/items/iguana_raw.tres` (D12) and the pot's `carne` ingredient row
- [ ] 1.4 The post row (D9), appended last in `creature_posts.tres`
- [ ] 1.5 The libreta note row (D11) in `apuntes.tres`

## 2. Brain

- [ ] 2.1 `CreatureWorld.is_midday()` (the sky's clock)
- [ ] 2.2 `PassiveFlee`: states BASK and BAY appended; rest facing and the look-round (D2); the blind side at rest only (D3); the noon scaling (D7); crouchers per `notices_crouching` (D5)
- [ ] 2.3 `PassiveFlee`: cornered with damage → BAY: face, windup, bite, rest, flee again when a step opens, calm when nobody is noticed (D6); a tired one still cowers
- [ ] 2.4 `PassiveFlee.on_struck`: the striker is noticed for `retreat_time_s` (D8)

## 3. Art

- [ ] 3.1 Hand-draw the iguana sheet (D10) and the raw iguana icon; build them with temporary recipes; append the recipe rows
- [ ] 3.2 `iguana_frames.tres` (idle, move, bask, bay, cower) and the `creature_art.tres` entry; art test lists and counts

## 4. Tests

- [ ] 4.1 `test_la_iguana.gd`: the numbers are data; front and back sight; crouchers seen; noon basking, half sight and speed; the look-round and the rest facing; from behind at noon caught by hand; cornered bites (twice in 3 s, cause `iguana`), flees again when a way opens, calms; tired cowers without biting; a blow is noticed; the hutía keeps its ways; raw iguana food, fire and pot; the posts on both keys, none elsewhere, earlier posts unmoved; album and note rows
- [ ] 4.2 `test_la_iguana_solo.gd`: on a real rocky key and storm key, one offline player through the session: iguanas stand there; caught from behind at noon; bitten at bay; the note's mark at noon
- [ ] 4.3 `test_la_iguana_net.gd`: a client draws the host's facing, BASK and BAY; a client's player is bitten on the host; a client catches one (gone on every peer, the raw iguana in the client's player's bag)
- [ ] 4.4 Run bot: step away from one at BAY; `--posts-off=`; `test_run_bot` still passes

## 5. Bands and docs

- [ ] 5.1 Bands on the rocky key and the storm key, with against without iguanas (careful, veteran, four, novice); record in design.md
- [ ] 5.2 Docs: BESTIARY row 27 as built, ISLANDS (rocky key, storm key), ITEMS (raw iguana), CONTENT_MANIFEST, TASKS
- [ ] 5.3 Final checks: import twice, smoke, the affected tests, the art tests, `openspec validate la-iguana`
