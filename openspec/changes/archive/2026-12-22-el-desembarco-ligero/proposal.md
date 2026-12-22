# Proposal

## Why

With the ground's drawing off the landing (`el-suelo-sin-tirones`), stepping onto the biggest reef still held the game for 0.9 s: the same island was read from its rows two or three times, the creature spawner went over the whole grid once per rule, and each sighted route flooded the sea again.

## What Changes

No cell, creature, find or roll changes: seeded bot runs play out exactly as before.

- An island is read once. The reading its preparation made on a worker thread is handed to the island that lands; the island's nodes share it.
- The creature spawner reads the grid once into a list of spawnable cells and picks each rule's cells from it.
- The open sea is worked out once for all the routes sighted from an island.

## Capabilities

### Modified Capabilities

- `build-verification`: a landing reads its island once.

## Impact

`scenes/levels/sandbar_island.gd`, `scripts/levels/generation/island_source.gd`, `scripts/levels/island_layout.gd`, `scripts/ai/creature_spawner.gd`, `scripts/routes/island_routes.gd`; tests in `test_el_desembarco_ligero.gd`. Solo: the tests run with one offline player.
