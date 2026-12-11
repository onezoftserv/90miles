# Proposal: loot-fling

## Why

A kill in la-pelea drops its loot in one stack under the body, and the death puff hides it. Don't Starve Together throws each dropped thing a short way out of the body in a little arc: the drop reads as a reward, and you see at a glance how much fell and where. The owner asked for DST's animation patterns.

## What Changes

- A killed creature's loot and what it had stolen land a short way round its body, 10 px out (under a tile, so on the same ground), each piece on a golden-angle spiral turned by the creature's name.
- `CoopSession.spawn_pickup` takes an optional `from`; the spawn payload carries it, and every peer draws the item flying from there to where it lies: 0.35 s, a 10 px hop. Throws longer than 64 px are not drawn (a client receives the payload).
- Drawing only: the item lies where it lies and can be taken from the first frame.

## Solo

Works the same with one player offline; `test_loot_fling.gd` has exactly one player.

## Calls made without the owner

1. Under a tile, not DST's longer throw: a longer throw could land loot in deep water or on rock.
2. No pick-up pop yet: a taken item is freed at once on every peer, so a pop needs its own drawn node; left for a later pass.
