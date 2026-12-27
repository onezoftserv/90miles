## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). Two of its worst findings were about the water's edge. A body went into the sea and came out of it in one frame: a whole person on the planks, then a head in the water 12 px lower, and after three seconds of climbing the head was a person again at the other end of the deck. Nothing splashed, nothing dripped, and a player who walked into the sea from a beach was cut in half between two steps. The other was the shark. On a crossing a small fin appeared from nowhere, stood still, and at the strike nothing happened: no rush, no jaws, no water. The tiger shark, the boss of the reef crossing, was drawn as that same small fin. Off an island the hunters jumped 31 px in one frame and then bit away from the swimmer. And whoever swam beside a moving raft was a still head while the whole sea ran past.

## What Changes

- **Falling in is an arc and a splash.** Whoever pushes at the edge totters over it with their arms up; the body goes over in an arc, through the water, out of sight, and its head comes up and bobs. A broken vessel drops its riders where they stand. Off a cliff it is a fall.
- **Climbing out is a body over an edge.** While the hold runs the swimmer hangs on the side and pulls; then the chest is up, a knee is on the planks, the body stands and walks to its place, and it drips for a while. A swimmer pulled out by a teammate looks the same.
- **Wading.** From a beach a body goes in on its feet, deeper with each step, with a ring at every foot, and swims only where the water is over its chest. It comes out the same way.
- **A swimmer keeps up.** Beside a vessel under way a swimmer who gives no orders strokes, faces ahead and leaves a wake. Companions in the water do the same.
- **A shark's pass is seen from beginning to end.** It comes up from astern, goes round off the hull, draws back, rushes, and its jaws close on the hull, or on the swimmer, at the instant the hit counts. It sinks away, comes round once more and leaves. Sent off, it turns and flees. The tiger's pass is drawn with the tiger.
- **A hunter strikes with its body.** The reef shark, the bull shark, El Tigre and the hammerhead turn to their prey, rush, and have their jaws on them at the strike, turned to them. The hammerhead swims under the planks and not across them.
- **Long animals turn.** An animal 24 px wide or more goes through its other view to face the other way, and never flips back and forth along a diagonal.

## Impact

- Specs: art-pass (six requirements added: "Into the water and out of it", "Wading", "A swimmer keeps up with the vessel", "A shark's pass is seen", "A hunter strikes with its body", "Long animals turn"; three modified: "Swimmers at the water line", "The fin stays off the deck", "El Tigre reads as the boss").
- Code: new `WaterPassage`, `WadeDepth`, `BodyWater`, `SharkPass`, `HunterSwim`, `SideTurn` and `FishSize` in `scripts/art`; `SeaMarks` in `scenes/art`; `CrossingSharks` in `crossing.tscn`; a few lines in `PlayerLook`, `BodyLook`, `CreatureLook`, `CreatureAnim` and the marks that hang on a creature.
- Data: `WaterTuning` and `water_tuning.tres`. Art: three small pictures from `tools/art/water_fx.txt` by the tool that is already there. No picture of a body or an animal is changed.
- Drawing only: no body, creature, time, hit or cost is moved or changed, and nothing new is sent.
