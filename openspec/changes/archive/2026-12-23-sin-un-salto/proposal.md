# sin-un-salto

## Why

A phone shows a program's icon on a ground of one colour from the tap on it until the program draws. For ours that is seconds, and the ground was the phone's own: on a phone in its light colours, a white sheet with our raft in the middle, and then at once the night of the title. Between the two there was also a moment in which the game had drawn nothing yet.

## What Changes

On a phone alone:

- The ground under the icon is the game's dark blue on every phone, the same that stands beside the title on a long screen.
- The first picture of the game's own frame is that same blue and nothing else, so it is there at once (before it, `se-ve-que-abre` shows a small scene on the same blue). The title is made and drawn under it, and then comes up out of it in under half a second.
- The check on the emulated phone fails when the start shows a light ground, and films the start for whoever reads it.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: only `PhoneFrame` makes a `PhoneOpening`, and only when it is what the program started with. The Windows program opens on the title's own picture (`desde-que-abre`).
- `tools/build/build.py` makes a phone's copy from a copy of Godot's template with that colour in it.
