# el-borde-es-tuyo

## Why

On most phones a finger that slides in from the left or right edge of the screen means "back". The stick is by one of them and the buttons by the other. With the phone's bars hidden the first such slide only brings them out, but for the next seconds any other one is a real "back", and in the game that opens the menu: a player who walks with a thumb that starts at the edge stops in the middle of a chase.

## What Changes

On a phone alone:

- While somebody plays on the glass, the game asks Android to leave both edges to it.
- In a menu, a window or the title, and with a gamepad in hand, the edges are the phone's, and its "back" works there as in any other program.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: only `PhoneFrame` uses `PhoneEdges`, and off Android it does nothing.
- `check_android.py` slides a thumb in from the edge, in play and in the menu, on a phone set to gestures.
