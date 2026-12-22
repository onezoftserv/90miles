## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). For everything that moves, 112 findings were recorded from the running game, and the worst was the players themselves: a player had one standing frame, a walk and two swim frames. They dug, built, crafted, hit, ate and rowed as a still figure with its arms down, often with their back to the thing. On a crossing the main thing a player does, rowing, had no oar and no stroke; a teammate could not see who was rowing. A tied rider and a sleeping one stood upright. A swing that missed was always drawn to the right, behind the back of a player who faced left.

## What Changes

- **Gestures for every composed figure.** From each look's own standing and walking frames, its head, trunk and legs moved in whole pixels and its arms drawn anew in its own skin and shirt: blink, look round, run, work, swing, eat or drink, hurt, talk, cheer, row with an oar, swim strokes, tread water, sit, nap and walk with full hands. One recipe serves all bodies, skins, hairs and outfits.
- **The player does what they do.** Holding interact, a teammate's hold, the bench, the paddle, a line said, a swing, a drink and a blow each show their gesture, turned to the thing. Left alone, the player blinks and looks round now and then.
- **Rowing has an oar**, on the side the rider rows on, on every screen. The crossing's play state now names who paddles on which side.
- **Tied riders sit; sleepers sit with their eyes shut.**
- **A miss goes the way the player faces.**
- **The legs keep the pace of the body**: the walk's steps slow with a slow walk and quicken to a run of its own.

## Impact

- Specs: art-pass ("Player poses", "Swimmers at the water line", "Frame budget" modified, "Body gestures" added), crossing ("Crossing play state on every peer" modified).
- Code: `gestures.py` and `gestures.txt` in `tools/art`, `GestureArt`, `GesturePainter`, `BodyGesture`, `LookComposer`, `PlayerPose`, `Facing`, `PlayerLook`, `SwingArc`, `Crossing`'s play state.
- Drawing only: nothing here moves a body, spends anything or changes a time.
