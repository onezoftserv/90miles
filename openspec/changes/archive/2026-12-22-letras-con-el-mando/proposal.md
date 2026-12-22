# letras-con-el-mando

## Why

The first thing the game asks is a name, and a friend's game needs an address. Neither could be written with a gamepad: A on a text field did nothing, so a player on the couch got up for the keyboard or stayed "Balsero" and could not join anyone. And the address had to be typed again on every visit, even a minute after the last game.

While looking at the letters in the large size, "fi", "fl" and "ff" showed as one joined shape that reads as another letter ("anfitrión", "oficial", "confía").

## What Changes

- A on a text field opens letters on the screen: the D-pad walks them and goes round the edges, A writes, X deletes, Y leaves a space, Start or "Listo" is Enter, B goes back to the field. Held, the D-pad and X go on. The window names the buttons as the player's gamepad prints them. A keyboard still writes in it and in the field.
- It serves the first-launch name, the name in Ajustes and the host's address (with ".", ":" and "-", and no spaces).
- "Unirse" opens with the address tried last: selected, to be written over, at a keyboard; with "Conectar" ready under A with a gamepad.
- The large font draws its letters apart.

## Impact

- Specs: `ui-shell`.
- Settings key `[play] last_address`, on this computer only. Works the same with exactly 1 player, offline; solo never asks for an address.
