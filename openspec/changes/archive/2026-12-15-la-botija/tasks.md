# Tasks: la-botija

## 1. Effects for the players nearby

- [x] 1.1 `EffectApplier`: a METER_ADD with target NEARBY_PLAYERS lands on every living player of the actor's session on the island within `radius_tiles` of the actor (the actor included; alone outside a session), each with its own limit claim; verify: a unit test with three bodies at 0, 4 and 7 tiles and a 5-tile effect lifts the first two, and a limited one lifts them once a day
- [x] 1.2 A meter effect's conditions are read for each player it lands on, with the players nearby as the party; verify: the Músico case of the spec passes, and a content scan test finds no other meter effect with conditions
- [x] 1.3 The HUD's effect line (D9): a nearby gain under a condition is said only while it holds, gains of one meter at once are said together; verify: the botija reads "Ánimo +5 · Hace ruido" alone and "Ánimo +10 · Hace ruido" with a Músico 3 tiles away, and a scan finds no other use with two gains of one meter at once

## 2. The botija

- [x] 2.1 `items/botija.tres` (D1): PLAY 20 s at a lit fire within 2 tiles, not spent, the two morale effects and the 8-tile noise `botija`; verify: the item test checks its fields, a play beside a fire lifts 5 once a day, a second note still makes a noise, no fire refuses with the fire line
- [x] 2.2 The icon `assets/art/items/botija.png` from a hand source through the item builder (D7); verify: `tools/art/check.py` and the art unit tests pass, the item test finds the sprite
- [x] 2.3 Sources (D6): the village's third house (glyph and legend), the generator shed's loot row at 0.5, the almendrón's start effect; verify: the village loads with 1 botija in the houses, the shed holds one on 30% to 70% of 80 hotels, starting the car hands the starter one; `test_item_sources` names the three sources

## 3. The note on every screen

- [x] 3.1 `botija_note` in `tools/audio/sounds.json`, generated, in the bank, in the `cue` tier, licence and credits lines (D5); verify: `tools/audio/test_sfx.py`, `test_mix.py` and the sound bank test pass
- [x] 3.2 `CreatureSoundTuning.noise_sound_ids`, the session's noise message and `CreatureSounds` playing it placed (D4); verify: solo hears its own note once; a host and two clients: the near client hears the host's note, the far one does not, and an unmapped noise reaches neither

## 4. Tests and docs

- [x] 4.1 `test_la_botija.gd` (item, effects, sources), `test_la_botija_solo.gd` (1 player, offline, through the shell: the note at a fire, the next day, no fire), `test_la_botija_net.gd` (host and clients: the fire's circle, the Músico, the note heard); verify: all pass
- [x] 4.2 Re-pins: the village's count (`test_el_caserio`), the shed's rows if a test lists them, the sound bank and the item art counts; verify: each re-pinned file passes
- [x] 4.3 Docs: `docs/ITEMS.md` (the botija's row: built, the cassette's half waiting), `docs/ISLANDS.md` (§2 the houses' botija always, §7 the shed's), `docs/CONTENT_MANIFEST.md`, `docs/LORE.md` (status table: *La botija* built), `TASKS.md` (the follow-up lines that name it); verify: each names what was built and what waits
- [x] 4.4 Final checks: import twice clean, smoke 0 problems, the art and audio tool tests, `openspec validate la-botija`, the scripts this change touches; done 2026-12-15, and the full suite in CI's three shards (265/280/275 scripts, 6466 tests) passed
