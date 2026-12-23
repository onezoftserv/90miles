## Why

In co-op you see your friend beside you: they blink when they are hit, their numbers float when they eat, a fish flies to their hands. You hear almost none of it. A friend can be bitten twice behind your back, lose their line in the middle of a run, or point at something from the other side of death, and the game stays silent. Two things a lone player does are silent too: getting up from sleep, and pulling at what has hold of them.

## What Changes

- **A friend is hit**: a dull thump and one short falling note, on the same muted trumpet that calls when a friend goes down. At once, from their side, about 6 dB under one's own hurt. A big blow is lower and louder.
- **A friend eats, drinks or is bandaged**: the sounds one's own hands make for it, softer, from where they are, as the last bite is drawn. Also when another friend feeds them.
- **A friend's fish** is heard as it reaches their hands.
- **Getting up** from a siesta, a night or a bed: dry leaves and cloth, one's own and others'.
- **A body dragged**: cloth sliding over sand, a pull at a time. Plain, with no joke in it.
- **A signal lost and found**: a radio note that breaks up and is swallowed by the hiss; and the hiss again, the note clear, and a second one above it. For everybody, wherever they are, and written on the screen with the written sounds on. For a guest whose host goes silent, the same two.
- **The dead who help**: a breath and one flute note where they point, a light knock where they nudged something. Softer than their warning.
- **Pulling at a grip**: a short tug for each press.
- Eight new sounds, sixteen files with their takes, all synthesised here.

## Impact

- Specs: `audio`.
- Code: `CompanySounds` (blows and meals, with the small `MealWatch`), `HandSounds` (a friend's catch, getting up, bodies dragged, the tug), `AlarmSounds` (the signal), `AnimaView` (the two marks), and their numbers. `ChangeWatch` can move what it remembers to a new key, for a friend who comes back under a new peer id. Nothing in the simulation changes and nothing new is sent.
