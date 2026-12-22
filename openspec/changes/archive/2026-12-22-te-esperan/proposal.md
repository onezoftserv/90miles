# Proposal

## Why

On main 9ab5cc35 four run-bots spend 38% of their time ashore beside a raft that is ready and waits for the dark; two spend 34% and one 21%. `la-espera` lets that time go by six times faster, but only while everyone on the island rests. Nobody who is still up is told so: "2 de 3 descansando" shows only over closed eyes, and a player on their feet sees a small "z" if a sleeper is in view. Without voice chat the sleepers wait for a friend who does not know it.

## What Changes

- A player on their feet reads how many rest and how to join them: "2 de 3 descansan. [R] y el tiempo vuela", or where to go when they cannot rest where they stand (shade, a fire).
- A resting player reads the name of the one still up when only one is: "2 de 3 descansando. Falta Papo".
- A resting teammate's row says "Descansa".
- No number changes: the pace, the thirst, who counts and what wakes a sleeper stay as they are.
- Solo: nothing changes, there is nobody to wait for.

## Capabilities

### Modified Capabilities

- `ui-shell`: adds "Friends who rest say so" and extends "Teammate state word".

## Impact

`rest_keeper.gd`, `run_hud.gd`, `teammate_block.gd`, `hud_text.tres`, the menu English. Drawing only: nothing new is sent.
