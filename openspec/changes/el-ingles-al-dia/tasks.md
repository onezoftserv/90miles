## 1. Words

- [x] 1.1 Read the English texts beside the Spanish, with the 546 that are new or changed since `el-ingles-parejo` read twice; fix wrong hints, stiff lines and flat jokes.
- [x] 1.2 One name for each item, creature, vessel, place and menu word; what a text asks for is what the bag calls it.
- [x] 1.3 Tests, specs and docs that quote a changed line quote the new one.

## 2. Screens

- [x] 2.1 The prompts to talk to the tourist and the lady of the cay read as sentences.
- [x] 2.2 A float over a player at the edge of the picture is read whole.
- [x] 2.3 A row of effects too long for its 50 glyphs says the risk first, solo test in both languages.

## 3. Checks

- [x] 3.1 `test_el_ingles_parejo.gd`: the settled names, and every talk prompt one offline player can read; `test_change_floats.gd`: the edge of the picture, solo.
- [x] 3.2 Twelve whole runs in English with a watcher on every label (seeds 1, 4, 5, 7, 8, 11, 12, 15, 16, 18, 21 and 23; one, two and four players): none in Spanish; what they showed cut or odd is fixed.
- [x] 3.3 Import, smoke, the tests that read text; the full suite in CI.
