# Design: el-mando-tiembla

## Reference games

- **Shattered Pixel Dungeon** (`WndSettings.java`: `chkVibrate`; `Button.java`: `Game.vibrate(50)`): a box in the settings that shakes once as it is ticked, and a shake on a long press. Borrowed: the box and its sample. Rejected: shaking for the interface; ours is for what happens to the body.
- **Brogue CE** and **DCSS** are played with keys and have nothing of the kind.
- **Don't Starve Together**: nothing here rests on it.

## Decisions

**D1. The shake is data beside the sound.** What is worth a shake already has a sound, played at the right moment for the right player and, when placed, quieter from afar. `SoundData.rumble` says how hard and `rumble_s` how long. A new blow gets its shake in the bank, with no code.

**D2. Only what happens to the player.** No steps, no work, no thunder every few seconds. A gamepad that shakes all day is one that people turn off.

**D3. Only the gamepad in hand.** It is the one pressed last, and none at all once a key is pressed, so two gamepads on a desk do not both shake.

**D4. On at first.** It is what a gamepad player expects, and half a second at most. Not tried on a real gamepad: the tests read what the engine was asked for.
