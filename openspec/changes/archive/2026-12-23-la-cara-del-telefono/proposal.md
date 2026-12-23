# la-cara-del-telefono

## Why

The first thing a phone shows of the game is its icon, and the second is what stands on the glass until the title is there. Neither was the game's:

- Godot stretched the 64x64 icon over the whole canvas of an Android icon. A phone shows only the middle two thirds of that canvas, cut into its own shape, so the raft lost both ends and the sun half its light.
- On a phone that paints every icon in one colour, the game was Godot's robot head.
- A start showed the small icon blown up and blurred, then Godot's logo on grey, then black, then the title.

This is what was left of the eighth piece of 1.5.

## What Changes

- `tools/art/phone_icon.py` draws the phone's pictures from the game's own icon: the sky and the sea carried on past its edges, the raft and its people on a layer of their own, their shape in one colour, the icon whole for old phones, and the icon at nine times its size for the start.
- The Android copy uses them, leaves Godot's logo out, and is the title's dark blue behind everything instead of black.
- The emulated phone takes a picture of its list of programs, where the icon is, and four of the start.

## Impact

- Specs: `phone-play`.
- **Windows is untouched:** nothing in `game/project.godot` changes, and the pictures are in a folder that Godot neither imports nor packs.
