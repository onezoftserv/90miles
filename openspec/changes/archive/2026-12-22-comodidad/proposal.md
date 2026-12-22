# comodidad

## Why

Some players cannot read 8 px letters from a couch, feel ill when the camera shakes, must avoid flashes, or cannot tap a key fast. The game had one switch for this, "Reducir destellos", and it was incomplete: a struck creature still flashed white, the coast guard's siren, the drone's light, the patrol chips and a creature's windup still blinked (the windup six times a second), and a bolt's crackle flickered. Breaking free of a boa or a crocodile could only be done by tapping.

## What Changes

- Ajustes has a "Comodidad" window, from the title and inside a run, with four choices saved with the rest:
  - **Letra** (Normal, Grande): what people say, signs and found texts, the libreta's card, notes, notices, prompts and bubbles, half as tall again.
  - **Temblor de pantalla** (Completo, Leve, Nada), now apart from the flashes.
  - **Reducir destellos**, moved here, which now also holds still every blink listed above.
  - **Zafarse manteniendo la tecla**: a held key counts as tapping while something grips the player.
- A speech bubble is as tall as its line (it could open with empty rows).

## Impact

- Specs: `ui-shell`, `player-movement`, `creatures-ai`, `art-pass`.
- Every option changes this install's screen, or the intents it sends. No message, no rule and no odds change.
- Not enlarged: the meters, the clock, the inventory's rows, the crafting list, the item card and the menus, whose rows are laid out to the pixel. "Escala" enlarges everything.
