## Why

The owner, playing alone (2026-12-23): "sleeping should make time go faster if everyone is sleeping, and also it didnt recover my energy". Their game's own log shows it: energy 3 at half past one, a small fire lit, asleep until dawn, energy 0.

Played again in a real window, both things turn out to work as written and to feel broken:

- **Energy was paid once, at dawn, and only for five hours of that night's sleep.** Whoever lay down after one in the morning, got up early or lost the fire got nothing. A small fire burns exactly those five hours, so lighting one and then lying down already misses.
- **The night ran six times faster behind a dark screen.** From nightfall that is 49 s of looking at "Durmiendo…", with the energy bar hidden and not moving.

## What Changes

- **Energy comes back every second of sleep**, 21 an hour of the clock, and it stays: getting up early, a raid or a dead fire lose nothing. Five hours fill an empty bar. Dawn pays nothing on top. Before: 50 at dawn, or nothing.
- **Waiting for the dark and a while in the family's bed rest the body too.** Waiting gives what a siesta does, without its thirst; the bed what a night does.
- **The night goes by in 15 s.** The pace while everyone sleeps goes from 6 to 20, with no longer steps of the world. The dominoes table, whose eyes are open, keeps 6.
- **The sleeper sees it.** The energy bar fills over the closed eyes, under a clock that races. The hint to lie down says how much it gives: "[R] Acostarte a dormir (+60 de energía)".
- **People keep real seconds.** At 20 times the pace, a friend's line would look dead between two signs of life and somebody at the door would have half a second to come in. Those, a dropped player's time to come back and a dead friend's crab count real time now. While a friend is out on a crossing the pace is the ordinary one, so nobody's raft crosses in four seconds.
- **Closing the game after a night's sleep keeps the energy.** A run gone on with had the hours, the thirst and the hunger of the night but the energy of the landing. What a meal gave still goes, for the meal is on the island again.

Where and when one may lie down, what wakes a sleeper and the health a rest gives do not change.

## Impact

- Specs: `survival-meters`, `weather-daynight`, `ui-shell`, `coop-networking`, `core-services`.
- Code: `rest_keeper.gd`, `sleep_lines.gd`, `rest_tuning`, `rest_overlay.gd` (new `energy_bar.tscn`), `survival_meters.gd` and `survival_tuning` (`sleep_night` and `sleep_energy` go), `screen_fade.gd`, `coop_session.gd`, `cangrejos.gd`, `run_save.gd`, `run_save_keeper.gd`, `speech_bubble.gd`, `meter_bar.gd`, eight lines of `hud_text.tres`.
- Docs: `GAME_DESIGN.md` §4, `ISLANDS.md`, and the pace in two changes not built yet (`y-la-balsa`, `y-la-balsa-otra-vez`).
