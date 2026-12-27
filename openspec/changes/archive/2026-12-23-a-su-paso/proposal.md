# a-su-paso

## Why

A phone's screen shows a new picture sixty times a second. A phone that needs a little longer than that for one of ours shows some for one turn of the screen and some for two, and a walk trembles, though the numbers say 45. The same phone draws 30 without a stumble, and heats less. We do not know which phones those are, and nobody who plays should have to find out.

A phone also runs on a battery, and somebody on a bus may want an hour more of it than a smoother picture.

## What Changes

On a phone alone:

- It starts at 60 pictures a second. If in play it draws fewer than 50 for 8 seconds in a row, it goes to an even 30 and stays there until the game is closed.
- Comodidad has a box, "Gastar menos batería", that asks for 30 from the start.
- The game looks at its buttons once a picture. A second tap that comes before it saw the first one end is held back for a picture or two; it was lost before, and a robot player on a busy computer found it.
- A copy made to be tried writes the change in the phone's log.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: `PhonePace` is used by `PhoneFrame`, which a computer never starts, and the box is put in by `FingerMenus`. The settings file has one more yes-or-no.
- The world moves at the same speed either way: at 30 it takes half the steps, each twice as long (`telefono-humilde`).
