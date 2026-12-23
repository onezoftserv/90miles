# Proposal: con-un-ojo-abierto

## Why
The night only runs fast once the whole party sleeps. Seen on 2026-12-23 in four real windows: with three asleep and one still gathering wood, the three looked at a dark screen that said "3 de 4 durmiendo. Falta Yuni" at the ordinary pace, up to five minutes of it, with nothing to see. It is the longest anybody waits on a screen in the game.

## What Changes
- While somebody of the party on the island is still up, whoever lies down keeps one eye open: they see the island and their friends, and the lines of the rest stand in a small window under the goal ("Con un ojo abierto…", the count, who is missing, how to get up).
- The eyes close when the last one lies down, which is also when the night begins to fly.
- No action prompt shows for somebody lying down: any key gets them up.
- Alone nothing changes: the eyes close at once.

## Impact
- Code: `scripts/world/rest_keeper.gd`, one line in `scenes/ui/run_hud.gd`, one line set in `resources/hud_text.tres`.
- Drawing only: energy, thirst, the pace of the clock and what wakes a sleeper are as before.
