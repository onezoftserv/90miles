# Proposal: de-cangrejo

## Why
A dead friend comes back once, on the next island (`el-que-vuelve`). In bot runs with four players the first to die still waits 10 minutes on average. Until then they can point, warn and nudge, all from a camera tied to somebody else: nothing they do moves on their own. The owner wants the game to laugh at its own troubles (2026-12-22), and dying is the biggest one.

## What Changes
- While they wait, the dead may go on as a small crab beside a teammate ashore, with a camera of their own.
- The crab walks near the living, carries one small loose thing at a time to where it is needed, warns of a threat with its claws, and tells jokes that lift the living a little.
- Nothing hunts it, it takes nothing from anybody, and it changes nothing about when its player comes back.
- The ánima stays for those who would rather watch, and at sea.

## Capabilities

### Modified Capabilities
- `coop-networking`: "Back as a crab".
- `ui-shell`: "The crab on screen".

## Impact
`game/scripts/animo/` (cangrejos, its tuning), `cangrejo_look`, `anima_control`, `spectate_view`, `run_hud`, `island_travel` (the keeper outlives an island), `world_item`, HUD lines, tests. Solo is unchanged: a dead player's run is over. No new input: it uses keys the dead had no use for.
