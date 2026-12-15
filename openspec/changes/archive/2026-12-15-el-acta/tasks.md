# Tasks: el-acta

- [x] 1 `PatrolData.capture_standoff_s`; the patrol boat waits 300 s
- [x] 2 `CreatureSpawner`: `hold_patrol` (from the island's start), `send_patrol_to_port` (now), the clock that brings each rule back (`_tick_port`), `patrol_in_port_s`; held rules draw no dice
- [x] 3 `PatrolRoute.to_port`: the squad goes with the boat
- [x] 4 `IslandTravel`: the visit's acta flag (`CaptureScene.ACTA_FLAG`, set by `_relocate`, cleared by `travel` and `crossing_ended`), the patrol held on a capture's landing, the landing in place (`_on_released_here`)
- [x] 5 `CaptureScene`: `travels`, `release_here`; an outcome that sends the party nowhere sets it down before the scene ends
- [x] 6 `beat_la_captura`: the staying outcome (priority 2), the port line in every outcome, the plea's release at priority 3
- [x] 7 Solo tests (`test_el_acta.gd`) and a host-and-client test (`test_el_acta_net.gd`); `test_capture_data.gd` counts four outcomes
- [x] 8 `docs/GAME_DESIGN.md` §9 and `TASKS.md`
