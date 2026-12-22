## Why

In 38 deaths of the run bot's careers (2026-12-22), 30 were thirst or drowning, and each of those had two tips. A player who dies of thirst three times reads the same advice at least twice, under the words "Pa' que no te pase otra vez" when it just did, and often with the same joke over it: in the last career read, runs 1 and 7 ended on the same line and the same tip, and runs 2 and 6 on the same line for the raft. The tips were also the first things anybody learns by themselves. The one a drowned player needs most, that two pieces of driftwood float a broken raft again, was nowhere on the page.

## What Changes

- A player's own row on the summary gives a tip they have not read, in order from the first thing to know on, and then the one read longest ago.
- Thirst goes from two tips to six, drowning from two to seven and hunger from one to three.
- When the run before ended the same way, the tip opens with "Otra vez la misma piedra. A ver si con esto: " in place of "Pa' que no te pase otra vez: ". No count of anything.
- Alone in the run, the one-liner of the row (for a death or for the way off) is also one not read before. With friends the run seed still picks it, so every screen shows the same.

## Impact

- Specs: `endings-progression` "What to do next time", "One-liner picked by the run seed", "Survivor one-liners".
- Code: `run_summary.gd` (`speak_anew`), `death_lines.gd` (`least_read`, which the libreta uses too), `libreta_keeper.gd`, `summary_row.gd`, `perfil_merge.gd` (what two windows read keeps its order), `game_shell.gd` (a run cut short is read when its summary shows); 11 lines in `death_tips.tres`. The profile's list of lines read takes these ids too and holds 256 instead of 96.
- Nothing is sent to another peer, and nothing in the simulation reads it. The same with exactly 1 player offline.
