## 1. The float's place

- [x] 1.1 `FishingLook.line_water` measures from the task's own place and never takes the cell thrown from
- [x] 1.2 Every other `while` of the game read for a step that can be nothing: none

## 2. Tests

- [x] 2.1 `test_las_manos_en_la_obra_solo.gd`: one player, offline: from over the deep, from a lone deep cell, and a cast after coming ashore
- [x] 2.2 `test_las_manos_en_la_obra_net.gd`: the client goes on, with the host's float, when it still draws the thrower over the deep (it hangs without 1.1)
