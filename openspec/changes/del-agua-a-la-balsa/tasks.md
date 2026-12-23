# Tasks: del-agua-a-la-balsa

- [x] 1. `tools/art/water_fx.txt`: the ring, the swimmer's wake and the loose foam, through `ride_fx.py`; `test_water_fx.py`
- [x] 2. `WaterTuning` and `water_tuning.tres`; `WadeDepth`; `WaterPassage`, the way in and out as pure drawing state
- [x] 3. `SeaMarks`: rings, foam, drops, splashes, wake, in one node each
- [x] 4. `BodyWater` in `PlayerLook`: totter, fall, plunge, rise, hang, heave, board, drip, wade, duck, keep up; the head anchor of a wader
- [x] 5. Companions beside a vessel stroke
- [x] 6. `FishSize` and `SharkPass`: a pass by the clock, for an animal of any length
- [x] 7. `CrossingSharks` in `crossing.tscn`: the reef shark's and the tiger's pass, at a hull, a board and a swimmer; sent off
- [x] 8. `HunterSwim`: the reef shark, the bull shark, El Tigre and the hammerhead turn, rush and bite
- [x] 9. `SideTurn` in `CreatureAnim`: long animals turn
- [x] 10. The tell, the mood marks, the blood and the notes bar follow the drawn animal
- [x] 11. `test_del_agua_a_la_balsa_solo.gd`, `test_del_agua_a_la_balsa_net.gd`; the fin's and the climb's tests say the new rule
- [x] 12. A second reading of all of it (23 faults: the climb's edge, the head anchor beside a hull, a dive on the way down, a killed shark, the board that is struck, a prey that changes, two swimmers), each with a test in `test_del_agua_segunda_mirada_solo.gd`
- [x] 13. Watched in the running game: fall, climb, wreck, wading, diving, a pass at a hull, at a swimmer and at a board, the tiger's pass, a shark sent off, the four hunters
- [x] 14. The raft's ropes (`jalen-parejo`) ride with the planks, straighten as they are pulled, and are pulled by hand; three tests in `test_del_agua_segunda_mirada_solo.gd`
- [x] 15. What it costs: the structures of the island left behind rest off the screen (`Crossing.ridden_by`'s list and the tall pictures' rest came with `computadora-humilde`); measured with `perf_probe.tscn`, old and new in turns
- [x] 16. A raft in tow goes down with its boat (`CrossingWreck.drag_under`, `CrossingTowLook`), with a test in `test_a_remolque_solo.gd`; and the drift gauge's test no longer hangs on how fast the computer draws
- [x] 17. The tide that comes up round somebody who stands still takes their name down with their head; a test in `test_del_agua_segunda_mirada_solo.gd`
- [x] 18. Who turns: the launch and the jet ski from the stern and the bow (`patrol_boat_ends.png`, `jet_ski_ends.png`, `PatrolLook.view`), a front view for the dogs, the hutía, the rat, the iguana and El Viejo; two tests in `test_del_agua_segunda_mirada_solo.gd`
