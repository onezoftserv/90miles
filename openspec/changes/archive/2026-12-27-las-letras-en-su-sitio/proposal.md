## Why

In the recordings of real play for one and for two (2026-12-23) the words of the HUD were the thing that moved most. A meter's row opened to say that Ánimo was at 100. The small texts of a change ("+17 Sed") were born over one head, ran across the body, a bubble and the notice strip to another place and came back. A speech bubble at sea hopped from over its speaker to under them and changed its shape in the middle of being read, and lay over the dog that hunted that player. The interact prompt went back and forth between two things that a walker passed. At sea each job had its plate in another place, sometimes on the player who did it. A boss's bar jumped by 40 px when a card came, and a call from the coast guard hung over the boat it was about.

Words that move cannot be read, and they take the eye from the raft, the animal and the friend.

## What Changes

- **A meter's row comes when it matters and stays**: Ánimo at 95 or more never opens its row for a small loss, and a row that has come stays 8 s at least.
- **Sleep comes and goes with its dark**: the prompt is gone before the eyes close, alone too, and the sleeper's picture and its lines come up with the dark and go down with the light, in the fade's own steps.
- **A change is written where it will stay**: the texts born together take their place once, rise their few pixels there and fade there. With words over the body and under it they rise beside it, and never on the arrow and the initial that point at a friend past the edge. A plate that comes over them later makes them fade sooner; they never run. The "+1" of a thing that is thrown comes as it lands.
- **A bubble keeps its side and its shape** for as long as it lives. It gives way by a few pixels, and changes side only when it could not be read where it is. Thoughts wait while something hunts the one who would think them. That the hurricane comes, and that it is here, does not. A bubble over an animal that hunts, or over a guard, lets it be seen. The night opens where the bubble is drawn.
- **The prompt stands still**: a walker's prompt changes only for a thing that has been the nearest for 0.2 s, and a press always goes to what is written. Aboard, a job's plate has one place, under the vessel, beside the stern line while that is out, and it makes way for a friend who swims there. A plate never lies on the one who works. A ring stops as soon as its thing can no longer be used, and one that is seen through ends with its finish.
- **A boss's bar gives way to a card** in steps over a quarter of a second, and goes back once the card is gone.
- **A call from far** has one place at the top of the picture when its speaker is off it, and keeps off players, guards and boats when they are on it.

## Impact

- Specs: ui-shell, survival-meters, inventory-hud, art-pass, guardacostas-stealth and creatures-ai (see `specs/`).
- Code: `MetersHud`, `RestOverlay`, `RestKeeper`, `ScreenFade`, `ChangeFloats`, `SpeechBubble`, `InteractPrompt`, `PressTimer`, `BossBar` with `BossPlate` and `BigBarCue`, `CallWindows`, `RunHud`, a few lines in `CoopSession` for the thoughts that wait, and two small new scripts: `Hunt` (what hunts now, from the synced states) and `HeldThoughts` (what waits meanwhile).
- Drawing only, but for one thing: aboard, a hold that its rider can no longer do does nothing at its end (`Crossing`). Each peer decides the rest for its own screen, nothing new is sent, and what a press does is the host's choice as before.
