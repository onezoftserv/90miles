# el-mando-a-la-mano

## Why

The menus can be worked with a gamepad (`el-mando-entero`) and its buttons can be changed (`las-teclas-tuyas`), but a run in its hands still had rough edges:

- The map had no button: Start, down twice, A.
- B, the "back" of every gamepad menu, did not close the crafting list, a talk, a trade, a found text or any other window of a run. It made the player crouch behind it, and only Start closed them.
- Crouching was B held down with the same thumb that presses A and X, so nothing could be picked up or used while hidden without letting go.
- Every gamepad was named as an Xbox one. A PlayStation gamepad has no "A" or "X" where the prompt says so, and a Nintendo one has them in other places: "[A]" is the button marked B.
- A run begun with the gamepad opened naming the keyboard's keys, and the mouse's pointer stayed on the screen.

## What Changes

- The map opens and closes with the gamepad's Back (View, Share, −) button, which can be changed like the rest.
- B closes every window of a run that Esc and Start close, and each window's foot says so. The press is not a crouch.
- The left trigger crouches too.
- Buttons are named as the gamepad in use prints them: Xbox, PlayStation (✕ ○ □ △, L1, Options) or Nintendo (B A Y X, ZL, +). "Cambiar teclas" lets the player pick the names, for a gamepad that passes for another.
- The device in use is known from the title on, so a run's first frame already names its buttons. The pointer hides while the gamepad plays and is back as the mouse moves.
- The Controles card lists "Ficha del objeto" and every button of an action.

## Impact

- Specs: `ui-shell`, `inventory-hud`.
- This install's input and drawing only: no message, no rule and no saved run changes. Works the same with exactly 1 player, offline.
- One settings key, `[play] pad_names`. A player who already gave the left trigger or Back to an action keeps it.
