## Why

The seven groups of the filmed play (2026-12-23 to 2026-12-27) went in one after another, each looked at by itself. This is what was left when all of them were in one game and looked at once more.

## What Changes

- **A fish that leaves goes down into the sea.** The remora shooed off the hull and the needlefish at daybreak swam a few tiles and were gone in one frame, over open water. They sink and pale in six steps, and the rule that nothing vanishes inside the picture at sea has no exception left.
- **A row of boards rises with the crest.** With three or four riders the last boards rose up to a second before the swell was under them.
- **The fall into the sea is seen.** A line of one's own opened in the frame of the blow, over the fall, and the number of what it cost jumped off its words. Nobody speaks of their meters in the first 1.5 s in the sea.
- **Words over a swimmer point at the swimmer.** Beside a hull the figure is drawn 12 px and more off its place, and what is written over it stayed behind.
- **No notes of a shark that comes for the raft.** The scrap and its pencil stood over the water before the fin came up and on the open jaws after.
- **No mark on words.** The small yellow mark of a job aboard covered a letter of what the rider said.
- **A rock keeps its light.** By night a rock that had struck went on in the dark, and its pool of clear water ran beside it.

## Impact

- Specs: art-pass ("What comes over the sea comes from outside the picture", "The vessel rides the sea" modified, "What is over a figure goes where the figure is", "A light on the sea goes with what it is on" new), ui-shell ("Spoken water lines", "Apuntes" modified), inventory-hud ("The prompt never covers a player" modified).
- Code: `CreatureMotion`, `CreatureLook`, `CreatureArtEntry`, `CreatureMotionTuning` and the art list; `CrossingRide`, `PlayerLook.off_of` and who asks it; `MeterVoices`, `ApuntesKeeper`, `InteractPrompt`, `NightDarkness`.
- Drawing only: no rule, number, message or line changes. With one player offline the same.
