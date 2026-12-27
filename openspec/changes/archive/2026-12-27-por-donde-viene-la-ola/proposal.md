## Why

Eight players filmed the game at normal speed and wrote down what went wrong for the eye (2026-12-23). At sea the biggest things had no entrance and the rewards had no way to the player. The big swell stood as a finished wall of foam in the middle of open water in one frame, and the Coast Guard's cutter was simply there, 120 pixels of ship already inside the screen: both came from the edge of the sea the rules count by, 24 tiles, and the picture is 40 wide. A fish fought for a minute was never seen. A coconut touched by a swimmer was gone. The line's strain, the one bar that says "let go", lay behind the player's own hair. The line was cast with hanging arms and stood 56 pixels astern in one frame. On a guest's screen driftwood blinked at the very moment of the blow and a warning went back to the old notice for four frames, and a swimmer who climbed aboard sometimes rose out of the planks in the middle of the deck. And a wave from the left threw riders off to the left, into its own face.

## What Changes

- **What comes over the sea comes from outside the picture and leaves to outside it**: the swell, both cutters, the fisherman's boat and everything that comes down the lanes or drifts past. The edge is the picture's own, whatever the window, the zoom or the phone. All of it lands on the beat as before.
- **The swell rolls on until it has left the picture**, thinner past the vessel. The cutter turns its bow the way it leaves and goes from where it lay, also after a lost chase.
- **What is won at sea flies to the hands**, from where it is drawn: a landed fish off the hook at the stern with the water running off it, what a swimmer touches, the sargassum's fish, the bale, an encounter's gift, the bottle. On every screen.
- **The stern line is worked by hand**: the arm goes back and out, the float flies, splashes and runs astern; after a fish it runs back out in half a second. The two bars of the fight lie at the feet of whoever holds the line, over everybody.
- **A guest's sea never steps back**: when the host's word is a moment behind the guest's clock, the guest waits for it. What strikes the vessel is looked for after the clock has moved, so nothing blinks at the blow.
- **Whoever climbs aboard climbs over the side they hung on**, whichever message comes first. Whoever only swims at the hull is a swimmer on every screen, however slow the line.
- **A swell throws riders off on the side it runs to.** Who falls does not change.

## Impact

- Specs: crossing ("Golpe de mar", "The cutter's sprite", "The fisherman's boat" modified; "A guest's sea never steps back" added), art-pass ("The big swell's crest", "What is won flies to the hands", "What goes over the side is seen to go" modified; "What comes over the sea comes from outside the picture", "The stern line is worked by hand", "Over the side they hung on" added).
- Code: `CrossingArt.picture`, the looks of the crossing, `TrollPoint`, `Crossing`, `CrossingSwell`; a new small file `SeaTakes` (`game/scripts/crossing`); a few lines in `FishingLook`, `BodyWater`, `Ambient`, `AdriftPoint` and `PlayerNet`.
- One rule moves: the side a swell throws a rider to. Everything else is drawing, or the time a guest shows. Nothing new is sent; the place told of a swimmer is the one at the end of the step, off the hull.
