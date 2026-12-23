# telefono-humilde

## Why

Many of those who will play on a phone have a cheap one: 3 GB of memory, a weak processor, a small battery. Measured on the game as it is, such a phone falls short of 30 pictures a second on the last reef at night, and works as hard while its owner reads a message on the bus as in a fight. We have no such phone at hand, and no way to know what one would do.

## What Changes

Only on a phone:

- **At 30 pictures a second the world takes 30 steps a second**, each twice as long, and not 60. The steps were half of the work. In a run with friends it still tells the others 60, because the copies tell each other's time by them.
- **What only tells is looked at in turns.** At 30 pictures, the sounds, the bars, the signs and the things lying about look for news in every other picture, half of them in one and half in the next.
- **A phone nobody touches is shown 30**, whatever it can draw: the title, a menu, a long piece of work, the player who waits for the night. The first touch brings the 60 back.
- **A copy made to be tried measures the phone it is on**: a press on its numbers in the title takes the player through the heaviest places for a minute and a half and says what each cost.
- `tools/build/measure_android.py` does it on an emulated or a real phone, with how long the game takes to open and whether Android closes it when other programs want the memory. GitHub runs it by hand on three cheap phones.
- `docs/release/android.md` says which phones we can promise.

On every machine, with nothing to see: a creature that is no soldier no longer draws a flashlight's glint it does not have, sixty times a second; of the hundred and thirty things one could press on an island, only those near the player are asked whether they can be; and what looks as it did a picture ago is not drawn again (the bars' words, the clock's, the glass's buttons and bag, a palm, the marks over heads when there are none).

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** `PhonePace` and `PhoneThrift` are used by `PhoneFrame`, which a computer never starts. Two counts of steps in `PlayerInput` and the host's time in `HostClock` now ask how many steps a second there are, and are the same numbers on a computer.
