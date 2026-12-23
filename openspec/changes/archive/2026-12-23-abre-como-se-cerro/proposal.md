## Why

The game takes a few seconds to open, and since `desde-que-abre` those seconds show the title's own picture. The window that shows it was still the engine's: always 1280×720 in the middle of the screen, whatever the player chose. Measured from the first moment, frame by frame:

- On a 1366×768 laptop, where the game opens on the whole screen by itself, the picture waited in a small window with a title bar and then lost it and moved.
- On a 1920×1080 screen kept on the whole screen, it waited at two times its size and jumped to three.
- On a 2560×1440 desk with a window, it grew from 1280×720 to 1920×1080.

## What Changes

- **From the second time on, the game opens as its window was**: on the whole screen or in a window of the same size at the same place, with the picture at the very size the title has. The title comes up over it and nothing moves.
- The first time ever it opens as before: nobody has chosen anything yet.

## Impact

- Specs: `ui-shell`.
- Code: new `BootWindow`; `GameShell.apply_display` leaves it the window; one line in `project.godot` (`project_settings_override`).
- Files beside the player's settings: `ventana.cfg` and, for a whole screen that is no whole number of times the view, `ventana.png`. Either can be deleted at any time.
- The rehearsal on a clean Windows (`tools/build/stranger.py`) opens the game twice more and compares the window that waits with the title's.
- Nothing on a phone: it has no window to size, and its opening is its own.
- No rule, text, saved run or message changes.
