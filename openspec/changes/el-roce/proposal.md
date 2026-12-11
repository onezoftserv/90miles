# Proposal: el-roce

## Why

The owner asked for Don't Starve Together's animation patterns. Scrub is where a player hides, but walking into a bush looks like walking onto a picture of one: nothing moves. In DST grass and bushes rustle as a character passes, which makes the world feel touched. For us it also teaches the stealth rule by eye: a careful body slips in quietly.

## What Changes

- When a player walks or runs into a bush cell, the bush's front rows (the part drawn over the body, `BushFront`) shake sideways one pixel either way for about a third of a second, then settle at the cell.
- A body that creeps in crouched or crawling does not rustle the bush.

## Solo

Drawing only on every peer, from the pose each peer already picks and the island's Brush layer. A solo test is added to `test_bush_front.gd`.

## Calls made without the owner

1. Only the front rows shake: the tile under them is part of the terrain layer, and a whole-tile wiggle would need a node per bush.
2. The rustle is a look, not a noise: hearing and the patrol's sight are unchanged. It does match the noise rule (walking and running are louder than creeping).

## Impact

Drawing only; nothing in the simulation changes and nothing is synced.
