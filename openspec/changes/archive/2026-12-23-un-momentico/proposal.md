# un-momentico

## Why

A phone is two to four times slower than a computer at the work a run needs before its first picture, and the game shows nothing while it does it: the button stays pressed and the picture stands still. Measured on a fast machine, one call each:

| | the call | the first picture after it |
| --- | --- | --- |
| A new run, the first of this launch | 1.0 to 1.4 s | 0.3 s |
| "Seguir" on the first island | 1.0 s | 0.3 s |
| "Seguir" on the last reef, its island made already | 1.6 s | 0.2 s |

`en-un-dos-por-tres` makes the kept run's island while the title shows, on every machine, and covers what is left of that. A second and a half of building the rest is nothing on a computer and may be five on a phone. On top of that, the night, the fog and the heat stop the picture the first time each is drawn, while their shaders are compiled.

This is the eighth piece of 1.5, but for the engine's own first picture.

## What Changes

- On a phone every run that is asked for, new or kept, alone or hosted, is loaded behind the line of `en-un-dos-por-tres` ("Un momentico, que la isla se está peinando..."), and no finger presses anything under it.
- Under the first of those lines, the shaders that a run needs later are drawn once.
- A copy made to be tried writes how long each wait was (`PHONE WAIT`).

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** `GameShell.covers_loads` is false there, and then the title's and the summary's signals call what they called before.
