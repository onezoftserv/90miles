## Why

Ten runs in a row, played in the running game (`docs/reviews/2026-12-22-play-again-review.md`), show that the game hides its own reasons to play again. It has six endings and never names, counts or hints at one. After a landing, everything the run won sits below the libreta the card has just read back, out of the frame, and a player with a keyboard or a gamepad cannot scroll to it. The hard background opens without a word. "Gástalos en Recuerdos" stands beside "Otra vez", which starts a run without passing by Recuerdos. Nothing says what is close.

## What Changes

- The endings this install's player has read are kept. The Recuerdos page turns to "Finales": the read ones by name, the others as "¿?" with how each is reached. The run log names the ending.
- The summary shows what was won right under the players: the ending and how many are read, the background, keepsakes and looks opened, the points while they still buy something, the level, and one thing to try next.
- "Recuerdos" on the summary opens the page over it, for solo, hosts and clients.
- Up and down scroll the summary's list.
- A closed keepsake says how far along it is; a boost the bank cannot pay reads dimmed.
- **Solo:** all of it is local to the install and the same with 1 player, offline.

## Impact

`Perfil` (a new section, the same version), `Finales`, `Recuerdos`, `Puntos`, `RunSummary`, `SummaryScreen`, `RecuerdosScreen`, `GameShell`, the six ending dialogues (a `hint` state). No price, cap or difficulty number changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `endings-progression`: the endings read, what is closest, the run log, the points line.
- `ui-shell`: the summary's order and its Recuerdos button.
