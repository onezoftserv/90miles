## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). The review of the land found that nothing on it moved while a player stood still. A palm leaned in the trade wind over grass, shrubs and trees that were painted boards. The shore's gulls and crabs all held one pose for minutes, two gulls side by side blinked in step, and a crab dug in by being squashed. The shallows were empty. The tide took a whole row of beach between two frames. A dolphin pod switched on at dawn like a lamp, all three dolphins in the same pose, and a fishing boat appeared in a place. A coconut shaken off a palm began to exist in the air beside it. The plain sand never changed its light under a sky that had clouds.

## What Changes

- **What grows answers the wind.** Trees, shrubs, grass and brush bend with the same wind as the palms: steady in the brisa, hard in a storm's gusts. On a calm day small puffs cross the island and stir the tips of what they pass. In dead air nothing moves.
- **The shore's animals have their own time.** A gull looks about, pecks, walks two steps; a crab lifts its claws and scuttles. A gull flies in and out and its shadow stays on the ground; a crab digs in row by row. They leave a spot the sea has covered.
- **Small life.** Fish in the shallows that a wading player scatters, butterflies on the flowers and dragonflies over the pools by day, cocuyos in the thicket by night, a flock of white birds that passes over now and then with its shadows on the ground.
- **Cloud shadows** cross the ground in fair weather, faintly.
- **The tide creeps.** The sea's edge runs over the sand in the last six seconds before a turn, in a line of foam; what comes out of the water is wet and dries. The final bar's flood does the same at each step.
- **Water rings** the piles, moored hulls, drowned trees and roots that stand in it, bubbles come up in the mangrove's mud, and light slides over a still pool.
- **An item catches the light** for a moment every few seconds, each in its own time.
- **Dolphins and boats come and go.** The pod surfaces one dolphin after another; a boat slides in from farther out and leaves the same way.
- **A coconut falls from its crown**: it lets go, the crown shows one fewer, it falls faster and faster to its shadow, throws sand and hops once.

## Impact

- Specs: art-pass (seven added; "Ambient wildlife scatters before a threat", "Trees and plants on the ground", "Changing ground drawn without a freeze", "A carrier keeps off the beach" modified), island-generation ("Coconuts in the wind" modified).
- Code: `LandWind`, `LandWindDriver`, `CritterBeats`, `SmallLife` and its parts (`Shoals`, `Flutters`, `PassingFlock`, `Cocuyos`, `CloudShadows`, `WaterMarks`), `LifeGround`, `LifeSeen`, `LifePart`, `TideCreep`, `ItemSparkle`, `SightingArrival`, `SightingPod`, `CocoFall` (new); `WildlifeCritter`, `WildlifeView`, `TerrainView`, `TerrainPaint`, `TideKeeper`, `WorldItemLook`, `DecorLook`, `RouteSightingLook`, `StructureLook`, `CocoDrops`, `growth.gdshader`.
- Data: `small_life_tuning.tres` (new), `breath` in the weathers that puff, `wildlife_tuning.tres`, `coco_drops.tres` (`fall_s`), the water feet and glints of the scenery in `decor_art.tres`.
- Art: `tools/art/small_life.py` draws nine sheets into `game/assets/art/life/`.
- Drawing only: nothing here moves a body, changes a time, a hit or a roll, and nothing new is sent.
