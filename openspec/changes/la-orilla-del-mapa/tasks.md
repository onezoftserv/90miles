## 1. The edge
- [x] 1.1 `PlayerBody.hold_inside` sets the camera's limits and the body's room; `IslandArrival.fit_camera` and `Crossing._bind_body` use it
- [x] 1.2 The body's step stops at the room, a captive's does not
## 2. Checks
- [x] 2.1 Solo: every side of the sandbar, the hurricane, a captive, a crossing (`test_la_orilla_del_mapa.gd`)
- [x] 2.2 Host and client stop at the same place (`test_la_orilla_del_mapa_net.gd`)
- [x] 2.3 The hurricane played again in two real windows
