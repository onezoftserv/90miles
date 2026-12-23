## Why

The animations pass gave every swing a stroke, every bite its jaws and every bird its wings, and the sounds stayed where they were. A blow was heard a tenth of a second before the machete reached the crab. A crab pinched, a dog bit and a rat nipped with no sound but the player's own cry. The crocodile's clap came a fifth of a second after its jaws had shut, and the pelican's splash after its dive, also when it dived on dry sand. The bench worked in silence, a float dipped in silence, and a storm's gusts blew at other times than the ones that cross the screen.

## What Changes

- **A hit is heard when it is seen to land.** The whoosh comes as the arm crosses, and the hurt and the death wait for the blow. A bare fist, a spear and a thing thrown go through the air each in its own way.
- **What bites is heard to bite**: claws, jaws and a rat's teeth, also when they shut on the air. The crocodile claps on time.
- **Animals land, dive, brake and fall**: wings that touch down, a splash only in water, a slide on the sand, a thump as a dead one comes down. The small crabs of the beach dig themselves in.
- **Fishing**: a blip at each nibble, and the plop of the line as it comes back.
- **The bench is heard**: a small mallet and a file by turns, and the work radio plays along as with any other work.
- **At sea**: the weed that lets go of the hull, and the water that closes over a wreck.
- **The gust one hears is the gust one sees.**
- 17 new sounds and four retimed, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `CreatureSounds` (a sound may wait), `HandSounds`, `SeaSounds`, `IslandSounds`, `WorldSounds` listen to signals the drawings already send; `CreatureData.bite_sound_id`; `WildlifeKind.settle_sound_id`; `SwingArc.stroke_in_s`. Nothing in the simulation changes.
