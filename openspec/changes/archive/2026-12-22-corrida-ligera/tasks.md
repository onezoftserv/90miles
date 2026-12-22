## 1. The run

- [x] `_set_speed`: clock, physics steps and frame cap together; the session's and the shell's clocks in game time
- [x] Pauses count simulated game time; a time limit holds in game time and in real time
- [x] Two islands and a whole run, four players, seed 1, at speed 2

## 2. CI

- [x] The `coop` job plays at `--speed=2`
- [x] The `coop` job is green at that speed on the pull request (#400: 7.7 minutes, where the last 26 took 13.2 at the median)
