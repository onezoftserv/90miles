## Context

`project.godot` named no boot picture, so Godot showed its own. `GameShell._input` hid the system's pointer for a gamepad (el-mando-a-la-mano); nothing drew one. The mouse in a run turns the wheel over the inventory, clicks a slot or a row of the crafting list and marks a spot for the party; walking and working are keys.

## Reference games

- **Shattered Pixel Dungeon**: `noosa/ui/Cursor.java` (`setCustomCursor(type, zoom)`) makes the pointer's picture again at the zoom of the scene, with the nearest pixel, and `scenes/PixelScene.java` asks for it as each scene opens; only on a computer. Borrowed: a pointer at the picture's own scale, made again only when the scale changes. Rejected: a pointer that a gamepad's stick moves about; here a gamepad walks the focus.
- **DCSS**: `tilereg-dgn.cc` (`DungeonRegion::pack_cursor`, `CURSOR_MOUSE`) draws a frame round the cell under the mouse. **Brogue CE**: `IO.c` keeps `rogue.cursorLoc` and draws the path to it. Rejected both: they walk where the mouse points, and here nothing in the world answers to it but the mark for the party, which draws itself.
- **Don't Starve Together** (wiki page "Controls"): the mouse walks and works, and the words of what a click would do stand by the pointer. Rejected: the prompt over the thing in reach already says it, by key.

## Decisions

1. **The system still moves the pointer.** The pictures go to `Input.set_custom_mouse_cursor`, so the pointer never lags behind the hand as one drawn in the scene would.
2. **One place says when it is a hand.** `GamePointer` looks at the control under the mouse each frame: a button or a slider that can be used gets the hand, one that is off the arrow. Anything else that takes clicks sets its own `mouse_default_cursor_shape`, so a new screen has nothing to remember.
3. **A glove, not a bare hand**: the players' skins differ, a canvas glove is anybody's.
4. **Three seconds and only in a run.** In the menus the mouse is the tool, so it stays. Over a slot or a button it stays too: it is pointing at something.
5. **The boot picture is a shot of the title**, not a drawing of its own: the change from one to the other is then only the buttons coming up. `capture_menus.tscn --only=boot_splash` makes it again after the title's picture changes, and `test_desde_que_abre.gd` fails when the two differ.
6. **No word on the boot picture**: the language is not known before the settings are read, and the logo is the same in both.

## Risks

- A system that takes no picture for a pointer keeps its own (`FEATURE_CUSTOM_CURSOR_SHAPE`).
- Pointers over 128 px a side are refused by some systems, so the scale stops at 8, which is a window over 5000 px wide.
