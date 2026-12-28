## Why

Found on a whole run of four, in Spanish, looking for words over words (seed 9853): three ways to have a friend's name on the screen and not be able to read it.

- "Balsero", the name that the arrow at the edge writes for a friend out of the picture, lay for 2.4 s on "Balsera", the name over the head of a friend who stood at that edge.
- A friend who stopped a few pixels past the edge left "Balser" there, cut, for 5 s, with their arrow and their whole name a few rows below.
- What the guard calls out, in its dark window, lay on a friend's name for 1.8 s: some ends of letters stuck out under it.

The arrows kept clear of every window, sign and bubble, and nobody had told them about the names over the heads. A name gave way to the prompt and to the plate of what a friend points at, and not to the window of a call, which is drawn over the same people.

## What Changes

- What an arrow at the edge writes is never on the name over a friend's head: it is said with the first letter, or not at all, as where a window is in the way. The arrow itself steps off that name where it has a place to.
- A name that the side of the picture would cut is not drawn, as at the top and at the bottom. In the picture it steps aside and is whole, as before; past the edge the arrow has it.
- A friend's name and strip go under the window of a call, and come back as it goes. The same for the name over a friend's crab.

## Capabilities

### Modified Capabilities

- `ui-shell`: "The look of a teammate's name over their head", "Teammate pointers keep clear and hide", "One sign gives way whole".

## Impact

`game/scenes/ui/teammate_pointers.gd`, `game/scenes/ui/name_tag.gd`, `game/scenes/ui/run_hud.gd`, `game/scenes/ui/interact_prompt.gd` (a comment). Drawing only, on each peer by itself: nothing is sent and no number of the game moves.
