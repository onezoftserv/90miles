# la-pantalla-en-negro

## Why

A phone that leaves the game and comes back sometimes shows nothing but black, with the sound on, until the player leaves again. We have seen it on GitHub's emulated phone: four times by chance, and then on purpose, by leaving and coming back over and over until it stopped and asking every thread of the game what it was waiting for.

It is the engine's. In Godot 4.7.2 Android no longer waits for the drawing thread when it takes the game's surface away or gives it a new one. If both happen while the thread is still at one long picture, the thread marks the new surface as bad for the fault of the old one, and nothing takes that mark off. A real phone draws faster than an emulated one and will meet it less, but its long pictures are the loads, and that is when people look at something else.

## What Changes

On a phone alone:

- When the game is in front again, Android's own thread looks every two seconds, four times, whether anything has been drawn. If nothing has, it hides the view and shows it again, and the picture is back.
- The phone's log says so.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: only `PhoneFrame` uses `PhoneSurface`, and without Android it does nothing.
- `check_android.py` meets it now and then on GitHub, for any pull request that touches the phone: that red check goes too.
