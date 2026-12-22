## 1. Rules

- [x] 1.1 `StayData`, `PoiData.stay` and the content check
- [x] 1.2 `StayChair` and `PoiFittings`, `IslandLayout.is_open_ground`
- [x] 1.3 `IslandTravel.end_stayed`, `CompanionKeeper.fates`, `RunSummary.stayed`
- [x] 1.4 `EndingScene` (`SE_QUEDARON`), `Perfil.keep_run`, the runs log, the summary's heading and card, the music
- [x] 1.5 `EndingArtData.hosts`

## 2. Content

- [x] 2.1 The house's stay, the prompts and lines in `hud_text.tres`, `en.po`
- [x] 2.2 `ending_se_quedaron` (scene and picture), one line for each of the ten companions
- [x] 2.3 Rosita's line about the chair

## 3. Tests

- [x] 3.1 `test_los_que_se_quedan.gd`: data, the chair's cell over 100 keys, the pick, the lines, the picture, the profile
- [x] 3.2 `test_los_que_se_quedan_solo.gd` (1 player, offline)
- [x] 3.3 `test_los_que_se_quedan_net.gd` (host and client, ENet)
- [x] 3.4 Import, smoke, the touched and neighbouring tests, the Python tool suites; the full GUT suite in its CI shards

## 4. Docs

- [x] 4.1 `GAME_DESIGN.md` §13, `ISLANDS.md`, `CONTENT_MANIFEST.md`, `TASKS.md`
