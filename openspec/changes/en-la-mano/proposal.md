# en-la-mano

## Why

Small things that tell a player the game was made for something else than what is in their hand:

- A blow shakes a gamepad and leaves the phone still: `PadShake` shakes only a gamepad in use, and the copy never asked Android for leave to shake.
- Lines name what a phone has not. A sleeper reads "Cualquier tecla pa' levantarte", Comodidad speaks of "la tecla" and "el mando", the title says that friends join "por IP en el puerto UDP 7777", and a connection that fails says "en esta computadora".
- A tap does not wake a sleeper. A press of the pointer never reaches the island's own view, so only the buttons on the glass did.
- Ten minutes of a call are ten minutes of the run on its summary.

This is most of the ninth piece of 1.5.

## What Changes

- What shakes a gamepad shakes the phone, softer blows shorter, under the same box in Comodidad, which there says "Vibración del teléfono".
- A phone has its own words for the lines that name a key, a gamepad or this computer, in Spanish and English.
- A tap anywhere gets a player who sleeps, waits or plays dominoes up.
- The time a phone is away is no part of a run's length, alone or as the host.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same.** The words are put in place by `PhoneFrame`, which a computer never starts, and taken away with it; `PadShake` asks `TouchNames.on` first; the shell gets one method that only a phone calls.
- The copy for Android asks for one more permission (`VIBRATE`), which Android grants without a question.
