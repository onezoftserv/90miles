## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). After every window had been looked at, two small things were left that nobody had drawn:

- A hurt teammate's name over their head was grey on sand, with half a shadow for an outline and a health strip one pixel tall. In a squall or at night, when friends get hurt, it could not be read.
- The wait before a run ("Un momentico, que la isla se está peinando") was a line of text on an empty blue screen, the only screen of the game with no picture.

## What Changes

- **The name has a dark line around it, and the strip a frame** with two pixels of health that turn orange and red where the player's own Salud row does. The night and the rain do not dim them.
- **The voyage's raft rides over the wait**, on its own bit of sea, a step up and down with the dots.

## Impact

- Spec: `ui-shell`.
- Code: `NameTag`, `LoadWait`.
- No new art (the raft is the run summary's), no text, no rule. When a name shows is the same.
