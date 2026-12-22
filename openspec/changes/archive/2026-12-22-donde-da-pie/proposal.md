# donde-da-pie: spent at the water's edge, you stand

## Why
Played as a newcomer, twice the sea took me while I worked on the raft. The raft is built at the shore, and at high tide the cell beside it is shallow water. Building costs energy; at 0 I "floated", and the current carried me 37 tiles the first time and out into deep water the second. Nothing on the screen said why. The water there does not reach the waist.

## What Changes
- In the shallows a player with no energy stands: no current carries them, and they can wade at the crawl's speed.
- Deep and brackish water are as they were: they drift, winded, until they get their breath back.

## Impact
- `movement_model.gd`, `terrain_query.gd`, `player.gd` (the winded state).
- Specs: player-movement. The host and a client's prediction run the same model.
- No difficulty number changes: energy, its costs and every speed are the same.
