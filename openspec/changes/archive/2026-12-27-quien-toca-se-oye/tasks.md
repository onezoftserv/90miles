## 1. Hearing it

- [x] 1.1 `MenuSounds`: the knock (`Said.KNOCKED`, once every `knock_gap_s`) and the volume's bar. `LobbyScreen` says the knock, `JoinScreen` says no for another version.
- [x] 1.2 `HandSounds`: what a friend puts in a build or in a job on the raft, and a heavy find that goes in with its weight, once.
- [x] 1.3 `CompanySounds`: no snore of one's own with one eye open, and the first as the eyes close.
- [x] 1.4 `LevelBar.small` lets the mouse go past.
- [x] 1.5 `HandSounds`: a heavy find that a boatman takes for his motor.
- [x] 1.6 `CompanySounds`: nobody snores over the bells of a death.

## 2. Checks

- [x] 2.1 `test_quien_toca_se_oye_solo.gd`: each with one offline player, and with friends in one session with no network; nothing old, nothing twice, and nothing changed by listening.
- [x] 2.2 `test_quien_toca_se_oye_net.gd`: a host and a guest over localhost: the knock and the no, the raft's job fed by either, a motor in each one's hands and off the ground, a guest who comes later, a share that changes with the number of players, a motor that Yoyo takes out of the guest's hands, and the one eye open.
