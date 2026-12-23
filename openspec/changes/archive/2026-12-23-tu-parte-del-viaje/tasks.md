## 1. A guest's part

- [x] 1.1 `GuestBook`: take, fits, put; `Perfil.guest_run`, saved and merged
- [x] 1.2 `LibretaKeeper` keeps it at each island and at the end of the session, puts it back once, clears it when the run closes
- [x] 1.3 A player who comes back to their body is watched again (`RecuerdosKeeper.watch`)

## 2. Checks

- [x] 2.1 `test_tu_parte_del_viaje.gd` with exactly 1 offline player; `test_tu_parte_del_viaje_net.gd` with a host and two friends: a drop, a line that comes back without closing the game up to the landing's summary, a run left for another day, another run
- [x] 2.2 The suites of the co-op save, the drop, the rematch and the profile; the smoke run
