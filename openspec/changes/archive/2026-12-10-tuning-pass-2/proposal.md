# Proposal: tuning-pass-2

## Why

After el-respiro and landing-grace the run bot (seeds 1 to 20) won 17 careful solo runs, 14 careful runs of four and 1 as a lone rusher. The traces of what was left show two things that are not the player's doing:

- **A whole raft can be lost in one crossing.** A raft that sets out at 100 and misses one rock (40) in a crossing that also has a squall (30, nothing avoids it) ends at 30, and the landing wear of 35 to 45 then loses it. On the late reefs that means building a raft from nothing on an island with two or three coconuts. Squalls at sea are more common since squall-pressure, so this got worse with wave 1.
- **Four players are short of water from the first island.** Consumables grow by 0.6 per extra player, so each of four gets 70% of what a lone player gets, while a stay takes a party as long as it takes one player. Four players were under 50 thirst on four or five islands of six, even in the runs they won.

## What Changes

- **Las amarras aguantan.** A raft that sets out whole (90% of its maximum or more) is never lost to the landing wear alone: the wear stops at 10. It still has to be mended (30 to launch, 90% to be whole again), but not rebuilt. A raft that sets out with less wears to 0 as before, and the sea can still break any raft. The launch prompt says "Entera: las amarras aguantan." when the raft would set out whole.
- **Water and food for a party.** `consumable_per_extra_player` 0.6 to 0.8: four players get 85% per head instead of 70%.
- **Data.** `crossing_tuning.tres` `lashing_wear_floor` 10, `lashing_hold_fraction` 0.9; `party_tuning.tres`.
- **The bot** mends until the raft is whole when it plays carefully, and its events now say what each island holds on landing and what the sea took from the raft.

## Solo

Both rules work with exactly 1 player, offline: the lashing rule is the same for one, and the party number does not touch a lone player. Three 1-player cases are added to `test_las_amarras.gd`.

## Capabilities

- Modified: `crossing` (ADDED "Lashings that hold"), `inventory-hud` (ADDED "The launch prompt names a whole raft"), `island-generation` (ADDED "Consumables per extra player").

## Impact

- Changed: `crossing_tuning.gd`/`.tres`, `vessel_integrity.gd` (`started`), `crossing_result.gd` (`launched`, optional in its dictionary), `crossing.gd` (one line), `island_travel.gd`, `interact_prompt.gd`, `hud_text.tres`, `party_tuning.tres`, `run_bot.gd`, tests.
- Measured (run bot, seeds 1 to 20): careful solo 18, careful four 18, lone rusher 1.
- A call of mine from 2026-12-08 is reversed: I had kept the 70% per-head squeeze.
