## What was wrong

Since Godot 4.4 a `LineEdit` has two states: focused, and being edited. While it is edited it takes every key, `ui_down`, `ui_up` and `ui_cancel` included, so the neighbours set in the scenes were never asked. `PadKeyboard.serve` already looks after the game's four fields, for the gamepad.

## Reference games

- **Shattered Pixel Dungeon** (`windows/WndTextInput.java`): a text window has its buttons under the field, and back closes it at once. Borrowed: one press goes back.
- **Brogue CE** (`IO.c`, `getInputTextString`): Escape gives the text up and leaves at once. Borrowed, the same.
- **DCSS** (`outer-menu.cc`, `newgame.cc`): the name is written on the same screen as the menu, and the arrows go from one to the other at any time. Borrowed: Down leaves the field.
- **Don't Starve Together** (wiki, "Controls"): menus are walked with the mouse or a gamepad; nothing to take.

## Decisions

1. **Only the three keys that have nothing to do in a field of one row.** Left, Right, Home and End move the caret as before.
2. **Down leaves only if there is something under the field.** With nothing there the key stays where it was.
3. **A word being composed (an input method) keeps its keys.**
4. **Esc is given on to the window,** which already knows what going back means: "Ajustes" keeps the name written, the first window keeps "Balsero".

## Solo

The test is one player, offline, at the first window of the game.
