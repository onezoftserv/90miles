## 1. The raft

- [x] 1.1 `CreatureWorld.on_raft` and `deck_of`: all of her as drawn; the rafts read once a tick.
- [x] 1.2 The way round in `CreatureBrain`; `NightRaid`, `PackHunt` and `NightThief` use it, and whoever stood there walks off.
- [x] 1.3 Her back edge, drawn behind her cells, counts; one caught under her leaves first (`_way_off`).
- [x] 1.4 `keeps_off_rafts` in the land crab's data; no pinch and no theft aboard; its page in the album.

## 2. The land crabs

- [x] 2.1 They come out where they may stand at that moment.
- [x] 2.2 Food with no way to it is let be for a while.

## 3. Checks

- [x] 3.1 1-player tests, offline: `test_la_balsa_es_refugio_solo.gd`.
- [x] 3.2 The run bot on the same seeds, before and after.
- [x] 3.3 The import, the smoke run, the tests that name what this touches, `openspec validate la-balsa-es-refugio`.
