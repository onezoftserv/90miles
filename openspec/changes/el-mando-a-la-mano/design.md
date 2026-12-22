# Design: el-mando-a-la-mano

## Reference games

- **Shattered Pixel Dungeon** (`ControllerHandler.java`: `ControllerType`, `setControllerType`, `customButtonName`; `SPDAction.java`): it tells Xbox, PlayStation and Nintendo gamepads apart by their name, on every press, and names their buttons accordingly; Select opens the journal and Start goes back. Borrowed: the three kinds, following the gamepad pressed last, and Select for the page the player consults. Added: the USB vendor id first, because a name can be anything, and a pick by hand, because a PlayStation gamepad often reaches a PC game dressed as an Xbox one.
- **DCSS** and **Brogue CE** have no gamepad play of their own that we found.
- **Don't Starve Together**: the community wiki's "Controls" page lists the original game's keys, not the gamepad's, so nothing rests on it.

## Decisions

**D1. B is taken, not shared.** B is "back" in every menu and crouch in play. `InputLabels.closes` answers for both Esc or Start and B, and hands the press to `PlayerInput.take`, which keeps an action out of the player's intent until its button is let go. Without it the player ducked behind the closing window. Interact is asked first: a player who gave B to it chooses with B, and Start closes.

**D2. Crouch on the left trigger as well as B.** It was the only free button under an idle finger. B stays, since players already use it; choosing another button in "Cambiar teclas" replaces both, as it does for Ctrl and C.

**D3. The shapes are glyphs of the game's own.** Press Start 2P and Pixelify Sans have no △ ○ □ ✕. Two small bitmap fonts drawn for this (`pad_symbols.fnt` at 8 px, `pad_symbols_large.fnt` at 16 px, with the arrows the large one lacked) are the fallback of each, so a label stays plain text everywhere and "[✕]" is as wide as "[A]". Words ("Cuadrado") would not fit the prompts.

**D4. By place.** The engine numbers buttons by where they are, so the lower one always interacts, whatever is printed on it. Only the name follows the maker.

**D5. The shell knows the device.** Each HUD kept its own "last device", born as the keyboard. The shell now keeps one from the title on (`InputLabels.current`), a HUD starts with it, and the libreta's first page names the device in use instead of any gamepad that happens to be plugged in.
