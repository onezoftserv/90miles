# sin-apretar

## Why

The game asks for a key held down more than for anything else, and for long: the raft's four stages take up to 120 s of it, a paddle is held for as long as the current pushes, a swell until it lands, a line until something bites. Crouching past a guard and running are holds too. That tires a hand on a keyboard and more on a gamepad, and a player who cannot keep a button down cannot finish a run. "Comodidad" already answers it for one case, breaking free of a grip.

## What Changes

- "Comodidad" gets two choices, both off on a fresh install:
  - **"Un toque en vez de mantener la tecla"**: a press of interact goes on by itself for as long as there is work: a hold that fills, a raft's stage, a paddle, a line being reeled, a teammate dragged, a heavy find carried. The next press lets go, and so does walking away. The keys that use an item, hand one over, open its card and open the quick chat take one press too. One press gets loose of a grip.
  - **"Agacharse y correr con un toque"**: a press ducks or runs until the next. A run also ends when the player stops, and a dive when the air does.
- While one press holds the work, the prompt says "[E] Soltar", with the ring or the bar of what is being done.
- Keeping the key down works as before with either choice on.

## Impact

- Specs: `ui-shell`, `player-movement`, `inventory-hud`.
- This install's own intents only: the host sees a button held, as from any player, and no rule, time or cost changes. Works the same with exactly 1 player, offline.
- Settings keys `[play] one_press` and `[play] toggles_pace`.
