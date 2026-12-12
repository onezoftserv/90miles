# Tasks: el-rastro

- [x] 1 `PatrolData.track_tiles`, `track_reads`; `patrol_boat.tres` 10 and 1
- [x] 2 `SearchCapture`: remember the lost player on `_lose`, read the tracks when a search of the lost place finds nobody (`_read_tracks`), forget them on a new chase
- [x] 3 Tests: `test_search_capture.gd` (tracked and found; past 10 tiles not found; water keeps no tracks; one read), `test_capture_solo.gd` (1 player, offline: moving on a few tiles is tracked and caught)
- [x] 4 The capture, squad, patrol and search test files alone; import; smoke
- [ ] 5 Host and client by hand; a played run by the owner
