# Tasks: la-jauria

## 1. Data and posts

- [x] 1.1 `CreatureData`: append PACK_HUNT to `Behavior` and add the "Pack hunt" fields (`den_warn_tiles`, `den_guard_tiles`, `prowl_tiles`, `circle_tiles`, `bite_cap`, `den_weather_ids` as a weather reference), each defaulting to off. `CreatureCounterData`: append SONG to `Trigger`. Verify: the content catalog's validation passes and every other creature file loads unchanged.
- [x] 1.2 `resources/creatures/perro_jibaro.tres` with D2's numbers, the meat ITEM_FED counter (DECOY, 45 s, 1.5 tiles), the SONG counter (CALM, 30 s), no loot, and codex, hint and sight line in es/en. It is drawn with the `dog` shape until its frames exist. Verify: the first `test_la_jauria.gd` cases ("the numbers are data", behaviour PACK_HUNT read by name) pass.
- [x] 1.3 Append the post row (D13) last in `creature_posts.tres`. Verify: the `test_la_jauria.gd` cases pass. 40 resort seeds stand 3–5 dogs within 4 tiles of the shed, the family's key stands none, and every earlier post stands where it stood without the row.
- [x] 1.4 Group checks: import twice, the smoke run, and the GUT run of the creature, posts and content tests pass.

## 2. The pack's machine

- [x] 2.1 `CreatureWorld.singer_near(position)` (D10). Verify: a unit case finds a Músico whose song plays within its radius, and finds none out of the radius, after the song or for a non-Músico.
- [x] 2.2 `scripts/ai/pack_hunt.gd` at the den: dry land only, never into the light, lamps or the raft ring; LIGHT_FLEE out of a light; DEN; GROWL within `den_warn_tiles`; the pressed den hunted with the pack call until the player is out; dawn resets the bite count and sends hunters home; den weathers keep it at the den at any hour (D3, D7). Verify: the unit cases for "The den by day" and "The pack keeps to its den in the hurricane" pass.
- [x] 2.3 The night hunt (D4, D5, D6, D8): PROWL within `prowl_tiles`, the straggler first, the pack call, the STALK ring, SET with the windup, DART at 1.6× for at most 1.5 s, the bite (cause `perro_jibaro`), BACK, the pack-wide pause, the bite cap. Verify: the unit cases pass. Four dogs never crouch or dart two at once, bites are at least 2 s apart, a walker is bitten and a runner is not, and a night among five leaves a still player alive at most 90 health down.
- [x] 2.4 Shelter and the give-up: a sheltered quarry is given up (tell, home, rest), and a downed, captive or taken one is dropped (D7). Verify: the unit cases for the shallows, the fire and the downed player pass.
- [x] 2.5 Meat (D9): the dart that takes meat in hand, the hand-over through `Feeding` (`fed`), ground meat while prowling or by day near the den, FEAST with the pack lying round, and the meat falling if the dog dies. Verify: the unit cases for the fish in hand, the stash in the dark, the coconut that is not meat, the hand-over and the kill pass.
- [x] 2.6 The song (CALM, D10), blows (BACK and the pack turning, D11) and the broken pack (COWED and the feat `break_perro_jibaro`, D12). Verify: the unit cases pass for the Músico's song, the dog out of earshot, the blow on a crouching dog and two kills.
- [x] 2.7 Docs: `docs/BESTIARY.md` row 28 as built. Group checks: import twice, smoke, and the GUT run of `test_la_jauria.gd` with the creature tests pass.

## 3. Art, album and libreta

- [x] 3.1 The hand source `tools/art/fixes/creatures/perro_jibaro.png` (D15): recoloured from the stray dog, then the growl, crouch and den frames fixed by hand. Build it with a temporary recipe and append the recipe row. Verify: the builder accepts it (palette, alpha, outline) and `python -I tools/art/test_creatures.py` passes.
- [x] 3.2 `perro_jibaro_frames.tres` (idle, move, growl, set, den; feast, calm and cowed on the den cells), the creature file's frames, and the `creature_art.tres` entry plus the art tests' lists and counts. Verify: the art GUT tests and `tools/art/check.py` pass.
- [x] 3.3 The libreta note row in `apuntes.tres` (D16: aware GROWL, STALK, SET, DART, BACK; mark SET) and the feat line in `feat_lines.tres`. Verify: the album and apuntes tests pass, a `test_la_jauria.gd` case reads the note's row and the feat, and a `test_la_jauria_solo.gd` case (the keeper needs the shell) shows the mark over a crouching dog only.
- [x] 3.4 Group checks: import twice, smoke, and the art and album GUT tests pass.

## 4. Solo and co-op

- [x] 4.1 `test_la_jauria_solo.gd`: on a real resort through the session, with one offline player. The dogs stand by the shed, growl and drive the player off by day, hunt and bite by night, the shallows end the hunt, a fish in hand is taken, and two kills break the pack and write the feat. Verify: it passes.
- [x] 4.2 `test_la_jauria_net.gd`: host and client. A client draws the host's DEN, GROWL, SET and FEAST, a client's player is bitten on the host (the meters sync), and a client hands meat over (gone from the client's player's bag, the dog in FEAST on every peer). Verify: it passes.
- [x] 4.3 Group checks: import twice, smoke, and the three `test_la_jauria*` scripts with `test_el_hotel*` pass. The storm tests that pin the standard key still pass.

## 5. Run bot, bands and docs

- [x] 5.1 The run bot (D17): the den cells off the grids while the pack is unbroken, the shallows while hunted, the novice exempt, and a `RUNBOT dogs` line in the table. Verify: `test_run_bot.gd` passes, and a pinned resort seed prints the dogs line.
- [ ] 5.2 Bands on the resort, pack against no pack (`--posts-off=perro_jibaro`), seeds 1–40 pinned to the hotel: careful, veteran, four and novice. Record them in design.md "Bands" and tune in D6's order if the pack takes the resort out of band. Verify: the table and paired test are in design.md.
- [ ] 5.3 Docs: `docs/ISLANDS.md` (the resort's dogs as built; "Not built" updated), `docs/CONTENT_MANIFEST.md` (the feral dogs noted on their line, which holds kinds not built yet) and `TASKS.md`. Verify: the doc lines name what was built and the follow-ups.
- [ ] 5.4 Final checks: import twice, smoke, the affected GUT batch, the art tests and `openspec validate la-jauria`.

## Workflow follow-up

- Open the pull request after el-hotel merges, cherry-picking only this change's commits onto main. First re-read main's `Behavior` and `Trigger` enums and fix `perro_jibaro.tres`'s ints if #248 or #249 landed first.
- Hand-off (via the coordinator): the resort has a pack at the shed; a test on a pinned resort that does not want it leaves it out with `CreaturePosts.left_out`.
