# Design

## The references

- **Shattered Pixel Dungeon**: a gamepad does not walk its menus. `ControllerHandler` moves a pointer with the stick, and `WndKeyBindings` answers clicks. Rejected: the arrows are how our menus are played (change `el-mando-entero`), so they must be right.
- **Brogue CE**: `buttonInputLoop` in `Buttons.c` gives each button of a menu its own key, and the focus follows the mouse only. Rejected for the same reason: eighteen actions, ten of them with a gamepad button too, have no letters to spare.
- **Shattered Pixel Dungeon** on telling a fault: `DesktopCrashHandler` speaks only of an error, as it happens. Borrowed nothing: what broke is often not a crash, and it is told an hour later from a browser.
- **DCSS** and **Don't Starve Together** were not consulted: nothing here changes how the game is played.

## Decisions

- **D1. Why the arrows left the row.** With no neighbor written, the engine takes the control whose edge lies nearest on that side, wherever it stands. A box as wide as the window, or a wide key, sticks out to the right of everything narrower. So each row says its neighbors. The first and the last of a row keep what the engine finds: there is nothing beside them to miss.
- **D2. A test that looks at places, not at names.** It opens each window in the real shell in both languages, takes every control the arrows reach, and asks that left and right go to whatever is drawn beside it. A window that is changed later is checked with no line added.
- **D3. A step that is off can have the focus.** Right from "Música -" at 100 % goes to a "+" that is off, as the volume in Ajustes has always done. Left brings it back.
- **D4. The last session with a run,** and only when this one has none: in a run, what broke is under the player's eyes. A session that crashed is kept as before; when both are there they go in the order they came, and the run on top is the newest. The three share the same 16000 letters.
- **D5. Past the foot is behind, for whoever stands.** The seven pixels came from the trees, where the trunk is solid and nobody stands that near. A house's front row can be walked, so there they were seven pixels of nobody. A find keeps them: what lies on a picture's own row is part of it or beside it, and it does not walk. A boat still opens on its very row (`NOTHING_UNDER`).
