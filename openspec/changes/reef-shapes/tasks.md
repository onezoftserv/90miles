# Tasks: reef-shapes

- [x] 1 `IslandShapeRow`, `IslandShapeData`, `IslandShapes` (deck, row, facing, shaped), `island_shapes.tres`
- [x] 2 `ChainData.shape_turns`, `shape_mirror`, `shape_transpose`, `shape_family_id`; the painter's hook and S, and the facing
- [x] 3 `IslandGenerator.generate` applies the shape after the stage; the report names it
- [x] 4 Each family measured at each stage (design.md); stages and walk scales set from it
- [x] 5 `test_reef_shapes.gd` (9 cases, two 1-player). Written after the code, against the measured behaviour, not seen failing first
- [x] 6 Tests that pin a reef pinned again (two hashes, shaped walk bands, the tour's growth, the novice's seed)
- [x] 7 Islands 3 to 6 looked at with `capture_journey.tscn` (run seeds 1 to 3: four outlines a run)
- [x] 8 Run bot, seeds 1 to 20 (design.md)
- [x] 9 Full GUT: 4,419 of 4,421; the two failures were one seep test pinned to a run seed whose first reef no longer has the cave, pinned to seed 20 and its file re-run (7 of 7)
- [ ] 10 Not done: host and client by hand
