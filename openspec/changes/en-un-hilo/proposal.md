## Why

Most runs that end, end slowly: of 58 lost runs of the careful bot, 32 were thirst and 3 hunger. Played by hand, the last half minute of dying of thirst looks like any other half minute. The bar in the corner runs down and pulses, a small heart sounds, the player says it every 20 s, and the island stays sunny and calm. Somebody looking at the beach finds out when they fall.

A hit already reddens the edges of the screen for 0.4 s. Nothing says it while the danger lasts.

## What Changes

- While Salud is nearly gone the edges of the screen stay red, deeper the less is left, and breathe slowly.
- It starts at 25 of Salud, and at 40 while a drain (thirst, hunger, poison, bleeding) is taking it: at 2 a second that is 20 s to do something about it.
- With "Reducir destellos" on it does not breathe.

## Impact

- `ui-shell`. `HurtCueTuning`, `HurtOverlay`, `MetersHud`. Drawing only, on each player's own screen; nothing is sent, and no number of the game moves.
