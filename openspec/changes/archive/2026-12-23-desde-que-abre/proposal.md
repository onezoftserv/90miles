## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). Two things on the screen were not the game's at all:

- The program opened on the engine's own grey picture and logo for as long as it loads.
- The mouse's pointer was the system's, a smooth white arrow of another size over a picture of whole pixels, and in a run it lay over the island all the time, though nobody walks with the mouse.

## What Changes

- The program **opens on the title's own picture**: the sundown, the logo and the raft, without words, at a whole number of screen pixels. When the title is ready its buttons come up over that same picture.
- **The pointer is drawn as the rest of the game is**: an arrow, a work glove that points over whatever a click presses, and a bar over a text field, each at the size the window draws everything else. A button that is off keeps the arrow.
- **In a run the pointer goes when it rests** for three seconds over nothing that can be pressed, and comes back as the mouse moves or clicks. With a gamepad it stays away as before.

## Impact

- Specs: `ui-shell`.
- Code: new `GamePointer` (a child of `GameShell`, no autoload), which takes over the lines that hid the pointer for a gamepad; the slots of the inventory and the crafting list's rows say that a click works on them.
- Art: `pointer_arrow.png`, `pointer_hand.png` and `pointer_text.png` by `tools/art/pointers.py`; `boot_splash.png`, the title's picture shot by `capture_menus.tscn`.
- No rule, text, saved value or message changes.
