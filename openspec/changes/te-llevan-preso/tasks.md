# Tasks: te-llevan-preso

- [x] 1. `PlayerBody.led_away` and `IslandArrival.keep_in_sight`/`out_of_sight`: out of play, and still drawn; `CaptureScene` uses them on an island, and whoever is held or landed is rid of them
- [x] 2. The host goes on leading whoever it caught while the scene plays; the rope is drawn for them (`CaptiveLook`)
- [x] 3. The camera holds a place of the world (`CaptureStage`)
- [x] 4. The launch waits for the scene (`PatrolRoute`)
- [x] 5. `BoatRider`: a figure in a boat's own drawing; the dinghy's and the launch's captives, the swimmer lifted aboard; the hull keeps shut round them
- [x] 6. A friend stays in the dinghy until it is at the launch; their view turns with a short fade (`SpectateView`, `CaptureStage`)
- [x] 7. The soldiers walk to the boat's sides, haul it and get in one after another; the bow stays (`SquadLook`, `DinghyCrew`, `DinghyLook`)
- [x] 8. The launch sails in and out with its light, and lowers its dinghy at its side (`PatrolLook`, `DinghyLook`)
- [x] 9. Soldiers, crew and whoever they lead stand in the water they are in (`SquadLook`, `DinghyCrew`, `Wading`, `BodyWater`)
- [x] 10. A party set down again opens on its beach, behind a short fade
- [x] 11. `test_te_llevan_preso_solo.gd` and `_net.gd`; the tests that asked for a hidden body while the scene plays (`test_capture_scene`, `test_lo_que_no_cupo`) ask for one out of play
- [x] 12. Watched in the running game, alone, as host and as guest, each piece beside a film of how it was before
- [x] 13. What two readers found: no thought, bubble, name or arrow stays with the body on the beach (`MeterVoices`, `SpeechBubble`, `NameTag`, `TeammatePointers`); the dinghy lets go of whoever it was waiting for when it goes (`DinghyLook`); the view is on the boat that made the capture, for the dead too (`CaptureStage`); the last one in is in the boat on their own screen (`CaptureScene`, `SquadLook`, `DinghyLook`); the launch that saw a raft sails in with its dinghy (`PatrolLook`, `SquadLook`)
