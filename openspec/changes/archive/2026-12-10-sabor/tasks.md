# Tasks

Built on 2026-12-10 in the shared wave-3 checkout.

## 1. Data

- [x] 1.1 `SaborSong`, `SaborTuning` (`game/scripts/sabor/`) and `game/resources/sabor_tuning.tres` (son 30, guaguancó 60, bolero 100). Verified by `test_sabor.gd` (`problems()` empty, the three styles, own rate below the teammate rate).
- [x] 1.2 `items/maracas.tres`: the NOISE effect names its source (`ref_id = &"maracas"`). Verified by `test_recetas_de_oficio.gd` (content still validates) and the solo test below.

## 2. The meter and the songs (host)

- [x] 2.1 `Sabor` as a child of `Oficio` on every peer; fill from work in reach, the slower own rate, grace and decay. Verified by `test_sabor.gd`.
- [x] 2.2 `play`, the song's Ánimo and energy, its end; `Oficio.work_factor` times `Sabor.work_boost`. Verified by `test_sabor.gd` (son, guaguancó's work speed, bolero's energy, one song at a time, below the first threshold).
- [x] 2.3 Exactly 1 player, offline, through the shell: own work fills it, the maracas start the son, the call shows, Ánimo rises. Verified by `test_sabor.gd`.

## 3. Net and drawing

- [x] 3.1 `CoopSession.tell_sabor` / `receive_sabor`; `Sabor.take_state` drops anything malformed. Verified by `test_sabor.gd` and `test_sabor_net.gd` (a teammate's work fills at the teammate rate, out of reach fills nothing, the client hears meter and song, a client's copy starts nothing, the teammate in reach gains the Ánimo).
- [x] 3.2 `SaborMark` on the Músico's own peer only. Verified by `test_sabor.gd` and `test_sabor_net.gd`.

## 4. Documents

- [ ] 4.1 `TASKS.md` and `docs/GAME_DESIGN.md` §10 (the lead adds the lines from the wave report).
- [ ] 4.2 Read the three roguelike sources once `reference/` is cloned and name files and functions in design.md.
- [ ] 4.3 The full suite on the merged branch (run by the lead).

## 5. After playing (owner)

- [ ] 5.1 Is 30/60/100 reachable in one island stop with two players? Is the guaguancó too strong with a Mecánico? Should each style get a short generated cue?
