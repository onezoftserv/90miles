# Tasks

## 1. The bed as data, the fitting and the day

- [x] 1.1 `BedData` (`scripts/data/bed_data.gd`: `day_s`, `hold_s`, `slept_flag`), `PoiData.bed`, and the house's bed inline in `pois/casa_de_la_familia.tres` (D1); `test_data_classes` and the content check accept it, and the check reports a bed whose day or hold is not positive; verify: a unit case reads the numbers, and only the house names a bed
- [x] 1.2 `Bed` (`scenes/levels/bed.gd`, an `Interactable`, `Bed_<poi id>`), stood by `PoiFittings.furnish` after the POI's other fittings; its prompt words in `hud_text.tres` (`lie_in_bed`), hidden for a player who cannot lie down; verify: the storm key's furnish holds `Bed_casa_de_la_familia` on the house's middle cell, which is roofed, and a resort key holds none
- [x] 1.3 `RestKeeper`: state `BED`, `lie_in_bed` (host; the order of refusals in D2), notes `BED_STORM` and `WOKE_BED` with their lines, `_step_peer`'s `BED` branch (the day counted, the restore, the flag, the waking), `_dawn` leaving it, `_sleepers` counting it, the title and the get-up hour on the overlay (D2, D5, D8); verify: unit cases with a stub rate sink and threat
- [x] 1.4 `MeterContext.cared_for`, `SurvivalMeters.tick` holding thirst and hunger and the empty harm, `SurvivalMeters.restore_all`, and `PlayerBody.REST_BED` set in `_meter_context` (D3, D4); verify: unit cases for the hold, the restore on a beaten body, and what it leaves alone
- [x] 1.5 Import twice, smoke run, the rest, storm key and fitting tests; verify: clean

## 2. Words, art, the bot

- [x] 2.1 Rosita (`rosita_talk.tres`): the offer in her after-storm chat, the invitation once `cama_familia_dormida` is set (D8); verify: her talk tests, the lines check
- [x] 2.2 Art (D7): `cama_familia.png` hand source, recipe, build, its frames (net up, net down), the bed's view on every peer, both `License.txt`, its row in `docs/ASSETS.md`; verify: the art tests pass and a capture shows the cot empty and slept in
- [x] 2.3 Run bot (D9): the storm key bed rule and the RUNBOT `cama` line; verify: a bot run on a storm key heading sleeps and is restored
- [x] 2.4 `test_la_cama_solo.gd` (1 player, offline, through the shell: the refusal while warned, the day in the bed after the storm, restored, the line, Rosita's invitation) and `test_la_cama_net.gd` (a client's hold through the host, the count, both in bed at the faster pace, both restored, a joiner); verify: both pass
- [x] 2.5 Import twice, smoke run, the tests touched; verify: clean

## 3. Bands and docs

- [x] 3.1 Bands: heading `storm_family`, this tree against the boat's tree, the same seeds (careful 20, veteran 10, four players 10, novice 10); record in the design (D10)
- [x] 3.2 Docs: `docs/ISLANDS.md` (the storm key's "Built as" and "Not yet"), `TASKS.md` (the follow-up struck, this change), the bed's row in `docs/ASSETS.md`
- [x] 3.3 Final checks: import twice clean, smoke 0 problems, `openspec validate la-cama`, the affected suites; the full suite in CI's three shards
