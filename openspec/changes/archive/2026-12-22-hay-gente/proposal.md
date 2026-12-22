# Proposal

## Why

The 2026-12-22 art review found that at night nothing on an island says that somebody lives there, and that the lighthouse, the one building of the run made to give light, gives none:

- **Caridad's lamp lights nothing one can see.** The quest ends with the lamp burning, the last crossing runs by its beam, and on the key itself the tower looks exactly as it did unlit.
- **The dark lighthouse is not dark.** The variant whose whole point is that nobody is left draws the same white, tended tower and the same open house.
- **Houses with people in them are black boxes by night**: Caridad's, the storm key's family's, the fishing village's three.

## What Changes

- Houses where people live have lit windows from dusk to dawn, with a small warm pool on the wall and the ground.
- On the dark lighthouse the tower has lost panes and paint and has creeper up its side, its door ajar, and the keeper's house is shut, boards over its windows and a black bow on the door.
- Once the lamp is lit, by Caridad or by whoever pours in the fuel, its glass burns, and at night two beams turn over the island.

All of it is drawing: no window and no beam shows a player to a patrol, holds off a crab or counts as light for a rule.

## Capabilities

### Modified Capabilities

- `art-pass`: two requirements are added; "A shelter drawn per chain variant" names another example, now that the dark lighthouse has a house of its own.

## Impact

New `scripts/light/window_lights.gd` and `scenes/art/faro_tower.gd`; `DecorLook.scene`; a group of glints that `NightDarkness` reads; one call in the island's furnishing; two pictures. The capture tool gains `--at` and `--flags`. No change to the simulation, the net or the run bot. Tests in `test_hay_gente.gd` (two with one offline player).
