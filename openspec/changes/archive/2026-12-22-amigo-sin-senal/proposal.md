# amigo-sin-senal: a friend whose signal is gone is said to the others

## Why

`vuelve-a-entrar` tells a client when the host goes silent, but not the reverse: when a client's line stops, the host and the other clients see that player stand still for the 15 to 30 seconds the connection takes to be given up. They cannot tell a lost friend from one who is reading a note.

## What Changes

- After 2 seconds without a word from a client, everyone else's notice row says "Se fue la señal de Papo." and his row in the teammate list reads "Sin señal"; when he is heard again the row says "Volvió la señal de Papo." once.
- A client in a run gives a sign of life four times a second, whatever its player is doing, so a downed or captive player, who sends no movement, is not taken for a silent one.

## Impact

- Specs: coop-networking, ui-shell.
- Code: `LineWatch` and `FriendWatch` (new), `CoopSession`, `PlayerNet.net_silent` in the player's synced state, `RunHud`, `TeammateBlock`, `hud_text.tres`, `en.po`.
- One new network message: older copies of the game cannot join newer ones, which the version check already says.
- Solo: no clients, so nothing is counted and nothing shows.
