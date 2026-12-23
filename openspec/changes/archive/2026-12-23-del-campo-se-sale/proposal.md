## Why

The first window of the game asks "¿Cómo te llamas?", in Spanish, with a button "Language: English" under the field. Played with the keyboard, Down does nothing there, Right does nothing, and Enter closes the window with the game in Spanish. The scene already says that the buttons are under the field; a text field that is being written in simply keeps those keys for itself.

The same goes for "Unirse": the arrows never reach "Pegar", "Conectar" or "Volver". And in "Unirse" and "Ajustes", which open with the caret in a field, the first Esc only stopped the writing, so it looked as if Esc did nothing; every other window goes back at the first press.

## What Changes

- Down and Up leave a text field for what is under or over it. What was written stays.
- Esc in a text field goes back from the window at the first press.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `ui-shell`: how a text field is left with the keyboard.

## Impact

`pad_keyboard.gd`, which already serves the game's four text fields (name on first launch, name in "Ajustes", address in "Unirse" and in the invitation). Nothing changes with the mouse or a gamepad.
