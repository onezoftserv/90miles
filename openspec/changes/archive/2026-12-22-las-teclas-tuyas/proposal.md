# Proposal: las-teclas-tuyas

## Why

No key or gamepad button could be changed. `docs/CONTROLS.md` left it for later, and the HUD already reads every key's name from the input map so that it could come. A left-handed player, one with a small keyboard or one who cannot reach Shift had no way to play.

## What Changes

- "Cambiar teclas" in the Controles card, from the title and the run menu, opens a window listing 18 actions with their key, and 9 of them with their gamepad button. Press one, then the new one.
- An input another action uses is swapped with it, and the window says with which. No action is ever left without a key.
- Esc, Enter, F11, the slot keys, Start, the D-pad and the sticks stay as they are: the menus and the strip need them.
- "Restablecer" brings the game's own back.
- The choice is kept in the install's settings, applied at launch and at once after a change. A spoiled section of the file gives the game's own keys.

## Capabilities

### Modified Capabilities
- `ui-shell`: ADDED "Changing keys and buttons".

## Solo

The input map is the install's own and nothing is synced, so solo and co-op are the same. A solo run's window leaves out giving an item and quick chat, as the card does. `test_las_teclas_tuyas.gd` plays with exactly 1 player, offline.

## Impact

New `key_binds.gd`, `keys_screen.{gd,tscn}`; `controls_card`, `pause_menu`, `game_shell`, `game_settings`; `en_menus.json`, `docs/CONTROLS.md`.

## Out of scope

- Mouse buttons, the sticks, PlayStation button names.
- Several layouts to choose from.
