# bajo-cubierta: a ship's rooms are shade

## Why

Seen playing the shipwreck reef as a first-time player would (2026-12-22): at noon, standing in the freighter's galley with a bulkhead on every side, the heat meter goes on climbing and the player says "Me va a dar una sirimba. ¡Sombra o agua, pero ya!". Rain falls on them there as well, and at siesta time the ship answers "Al sol no hay siesta". Of the whole ship only the nine cells of the camp, under the tarp in her bow, were shade: the shade of an island is one list of cells per shelter, and nobody had told the rest of the ship.

A run spends about two and a half minutes aboard alone, most of them by day. They should be the cool minutes of the island.

## What Changes

- Every floor of a ship's rooms, sound plate or rotten, is shade and a roof: the noon sun, the rain and the hurricane stay outside, and a siesta or the wait for the dark can be had there.
- A hole where a plate gave way and the flooded engine room are water, with water's own rules, as before.
- The buoy's steel deck has no deck over it and stays in the sun.

## Capabilities

### New Requirements

- `survival-meters`: "Under a ship's deck", beside "Mangrove canopy".

## Impact

- `game/scripts/player/terrain_query.gd` (`under_deck`), `game/scripts/player/grid_terrain.gd` (`is_shaded`, `is_roofed`, `is_sheltered`), `game/scripts/art/terrain_paint.gd` (the painted shade reads the shelters' own cells).
- Everything that asks for a roof answers alike aboard: the squad does not see a fire's smoke from her rooms, and the patrol plane does not see a player there.
- The camp's cells, the layout's text and every seed are what they were. Nothing is sent: every peer has the ground.
