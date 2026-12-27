# Proposal: hasta-aqui

## Why
A whole evening for two in real windows (2026-12-23) ended at sea on the first night. Two things about it were not the game's difficulty:

- A waterspout came from the left and the row said "Remen pa' la derecha, ¡ya!". Read by a new player that is the D key, and holding it walks off the raft. The call for a rock already says it well: "¡Vete pa' la derecha y rema!".
- Both friends lay on the ground with nothing to drink. Nobody could come, and both looked at a dark screen for up to 90 s before the end.

## What Changes
- The waterspout's call uses the rock's words.
- A player on the ground whom nobody can help, with nothing that would stand them up, may hold interact for 1.5 s to end their wait. The row under the goal says so.

## Impact
- Code: `player_input.gd`, `coop_session.gd` (one new request to the host), `use_plan.gd`, `rest_keeper.gd` (the hint row), `crossing.gd`, `party_tuning.tres`.
- No difficulty number changes: the wait still lasts as long for whoever wants it, since the coast guard may yet pick them up.
- Alone there is no such wait: a lone player has the 12 s last stand.
