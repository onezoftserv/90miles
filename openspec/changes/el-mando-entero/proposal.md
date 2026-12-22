# Proposal: el-mando-entero

## Why

Trying every screen with a gamepad alone (2026-12-22) showed that no button in any menu could be pressed: Godot 4.7's own `ui_accept` and `ui_cancel` have no gamepad button, and the project never added one, although the specs, `docs/CONTROLS.md` and the comments all say A and B work there. The D-pad moved the focus and nothing else happened, so a player with a gamepad could not even start a game. The older tests missed it because they sent the action, not the button.

The same pass found smaller faults: the louder volume button was out of the D-pad's reach; with "Tu oficio" or "Tu pinta" open, the focus walked to the buttons behind; F11 left an open Ajustes showing the old value; choosing a pixel filter put a resized window back to its first size; a window could be made smaller than the view; the quick-chat wheel read only the first gamepad; and in co-op, opening and closing the menu over the crafting list let the player walk with the list open.

A solo run also went on when the player switched to another window or their gamepad ran out of battery.

## What Changes

- `ui_accept` gets gamepad A and `ui_cancel` gets gamepad B, beside the engine's own keys.
- A window opened over Ajustes or the lobby keeps the focus. The volume buttons are neighbours.
- A solo run opens its menu, and so stops, when the game's window loses the focus or a gamepad is unplugged. It goes on only with "Seguir". Co-op never stops.
- F11 shows in an open Ajustes. The pixel filter alone no longer sizes the window. The window is never smaller than 640×360.
- The menu gives a panel's hold on the player back to that panel. The wheel reads any connected gamepad.

## Capabilities

### Modified Capabilities
- `ui-shell`: ADDED "Menus with a gamepad alone", "The window follows the settings".
- `coop-networking`: ADDED "A solo run waits for its player".

## Solo

Every fix is on this install's own screen. `test_el_mando_entero.gd` plays with exactly 1 player, offline, through real gamepad events.

## Impact

`project.godot`, `pause_menu.gd`, `game_shell.gd`, `settings_screen.{gd,tscn}`, `lobby_screen.gd`, `menu_look.gd`, `quick_chat_wheel.gd`, `game_settings.gd`, `docs/CONTROLS.md`. Nothing is synced.

## Out of scope

- Changing keys and buttons: the next change.
- Typing a name or an address with a gamepad (no on-screen keyboard; both have a default or an invite).
