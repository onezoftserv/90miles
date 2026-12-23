# con-los-dedos

## Why

Version 1.5 is the game on an Android phone (owner decision, 2026-12-22), after v1 on Windows and before v2. The export worked at the first try and the game was unplayable: it listens to keys and to a gamepad, and a phone has neither. The owner also wants something to try on a real phone early.

This is the first step: enough to start a run, play it with two thumbs, leave the app and come back, and join a friend's game on a computer. What a phone still lacks to be comfortable is in `TASKS.md`, "v1.5".

## What Changes

- On a phone the program starts in `PhoneFrame`, which holds the very same shell a computer runs. The picture stays 640×360 at a whole-number scale in the middle of the glass. The bars a wide phone leaves at its sides hold a stick and buttons.
- The buttons send a gamepad's events, so the run hears nothing new. A prompt names a button by the picture that is on it.
- Any other finger is a pointer on the picture: it presses menus and picks slots, also a little beside them, while a thumb walks.
- The phone's back closes what is open, or opens the run's menu. Leaving the app lets go of everything, pauses a run played alone and keeps it.
- On a phone's first launch the words are large and work needs one press. The phone's keyboard comes when a name or an address is tapped. An oficio and a recipe take two taps, one to read and one to choose. Ajustes and Controles leave out what a phone has not.
- `tools/build/build.py --for android` makes the program to install. `.github/workflows/android.yml` plays its first minute on an emulated phone when a pull request touches what only a phone uses.

## Impact

- Specs: new `phone-play`; `build-verification`.
- **Windows looks and plays the same.** `PhoneFrame` is never loaded there, and every line shared with it asks `TouchNames.on` or `GameShell.framed`, which only it sets. `test_con_los_dedos.gd` holds this.
- Not done: no store, no release, no key of the owner's. Nobody has played it on a real phone yet.
