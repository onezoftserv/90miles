# Proposal: el-recogido

## Why

Taking something from the ground makes it vanish: nothing shows who took it or where it went, which matters most in co-op when four players loot one kill. In Don't Starve Together a picked-up thing visibly goes into the hands. The owner asked for DST's animation patterns.

## What Changes

- When the host gives a ground item to a player, every peer draws its icon flying from where it lay into that player's hands in 0.22 s, with a small hop, shrinking to 40% (`TakeFly`, `CoopSession.show_take` / `draw_take`).
- Drawing only: the item is in the bag at once, as before.

## Solo

`test_el_recogido.gd` has exactly one player, offline; `test_la_pelea_net.gd` checks a client draws it (and the loot-fling flight) too.

## Calls made without the owner

1. Every peer sees it, not only the taker: in co-op, who took the meat is the point.
2. No sound of its own: the pick-up sound already plays.
