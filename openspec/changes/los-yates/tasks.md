# Tasks: los-yates

## 1. The flat and the variant

- [x] 1.1 `YachtFlatPainter` (rule `YACHT_FLAT`), `Placement.BERTH`, `PoiPlacer.sites`; `test_los_yates.gd`: only deep water changes, six berths, a short island paints nothing
- [x] 1.2 The variant `yates` on `wreck_freighter.tres`, `caseta_club.tres`, the wreck's hint, the watch by the blue raft; 20 seeds build with no fallback, the freighter's text and hash are unchanged
- [x] 1.3 The GUT pre-run hook holds the freighter

## 2. The yachts

- [x] 2.1 `SunkenVaultData`, the six `yate_*.tres`, `ContentValidator.check_sunken_vault`, `test_item_sources`
- [x] 2.2 `SunkenVaults` and its lines; `test_los_yates.gd` and `test_los_yates_solo.gd`: three dives open three and bury three, a short dive opens nothing, four divers open three, what does not fit floats up, the notes from the shore
- [x] 2.3 El Tigre's beat over the yachts
- [x] 2.4 `test_los_yates_net.gd`: a client's dive, the same states on both, a joiner

## 3. Art

- [x] 3.1 The hand-drawn sheet, its recipe and licences; `tools/art/check.py` and the art tests pass; a look at it in the running game

## 4. Docs and final checks

- [x] 4.1 `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/ITEMS.md`, `tasks/los-yates.md`
- [x] 4.2 Run bot: careful, veteran, four players and novice, the yachts pinned against the freighter, paired; recorded in `design.md` for the difficulty thread; nothing tuned here
- [x] 4.3 Import twice, smoke, the change's tests and the whole suite

## Workflow follow-up

- Archive the change once it merges (`/opsx:archive`).
