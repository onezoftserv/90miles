# Tasks

## 1. Data, the battery and the radio

- [x] 1.1 `RadioData` (D9) and `PoiData.radio`; `pois/cueva_de_la_radio.tres`: its radio (battery `wreck_battery` at 2 tiles, power 1.5, hold 3, hiss 30, hear 8, Ánimo 10, sound `radio_sintonia`) and the four broadcasts (D7); verify: unit cases (the values, four broadcasts in order, generic stations only, both languages, a soft version where it swears, bodies within 330 characters)
- [x] 1.2 `HeavyLoads.poi_finds` and `battery_cell` (D2), laid in `setup` after the rolled finds and before the cargo; verify: unit cases (the battery 2 tiles from the cave on both looks of the rocky key for run seeds 1-20, reachable, on no standing cell; the same cell twice; none on a sandbar; the rule widens when the ring is full)
- [x] 1.3 `RadioSet` (D3, D4, D5, D6), stood by `PoiFittings`: `powered()`, `usable_by` (can act, on the island, not during the contest's show), the host's decision on a hold (dead, static, nothing left, the next broadcast), listeners, the Ánimo once, the quip once; verify: unit cases (power at 1 tile and not at 2; the start from the run seed; the hiss; nothing left; the Ánimo once per player; a far player hears nothing)
- [x] 1.4 Words in `hud_text.tres` (D7): the prompt `tune_radio`, its target and the lines `onda_corta_muerto`, `onda_corta_ruido`, `onda_corta_nada`, `onda_corta_viva`; verify: unit cases (each line in both languages)
- [x] 1.5 Content check (D9): a battery that is not a heavy find, numbers not positive, a sound the bank lacks, no broadcasts, a repeated id, a broadcast missing an id, a station or words; verify: fixture cases and the shipped content clean
- [x] 1.6 Import twice, smoke run and the touched suites (`test_content_validator`, `test_data_classes`, `test_heavy_loads`/`test_lo_pesao`, `test_el_concurso`, `test_la_piedra`, the new unit file); verify: clean

## 2. Look and sound

- [x] 2.1 The dial and the waves in `RadioSet._draw` (D10), nothing while the contest is on the air; verify: unit cases read the look state (powered, waves after a broadcast, quiet during the show)
- [x] 2.2 `radio_sintonia` (D10): its recipe in `tools/audio/sounds.json`, the generated `.wav` with its import and credit, the `sound_bank.tres` row; the tests that pin the bank and the tool's list re-pinned with dated comments; verify: the four Python tool suites pass and `test_sound_bank` passes
- [x] 2.3 Import twice, smoke run and the touched suites; verify: clean

## 3. Solo and co-op

- [x] 3.1 `test_la_onda_corta_solo.gd` (1 player, offline, through the shell on a rocky key): the dead line with the battery where it lies; the battery dragged to the radio and set down, the quip once; a tune plays the broadcast the run seed starts at and gives 10 Ánimo; a tune at once reads static; 30 s later the next broadcast plays and the Ánimo stays; after all four, nothing left; while the contest is on the air no tune is offered; verify: passes
- [x] 3.2 `test_la_onda_corta_net.gd`: a client tunes and hears, the host's far player hears nothing; a refusal reaches only the tuner; the battery's index is the same on both peers; verify: passes
- [x] 3.3 Import twice, smoke run and the touched suites; verify: clean

## 4. Bands and docs

- [x] 4.1 Bands (D11): heading the rocky key (careful 20, four players 10) and the shipped journey (careful 20), the cliff fire's tree against this one, the same seeds; record in the design
- [x] 4.2 Docs: `docs/ISLANDS.md` §5 ("Built as", "Not yet"), `docs/CHARACTERS.md` (El Loco, Radio fragments), `docs/ITEMS.md` (Car battery, Radio fragment), `TASKS.md` (the follow-ups struck, this change)
- [x] 4.3 Final checks: import twice clean, smoke 0 problems, `openspec validate la-onda-corta`, the full suite in CI's three shards

## Workflow follow-up

- Archive `la-onda-corta` with the thread's other merged changes in one docs PR.
