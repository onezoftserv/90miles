## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). The lobby, looked at by itself, is a narrow column of ten lines: four names one under the other, three lines about addresses, and five buttons down the middle at three widths. Nothing in it is drawn. It is also the one place where friends wait for each other, and "Tu pinta" sits right there: each one picks a look that nobody else sees until the run has begun.

## What Changes

- The lobby shows the raft at sea with everybody aboard standing on it, each over their own name, in the clothes of their seat and the look they picked. A free seat is an empty place on the deck over the word "Libre".
- A look picked in the lobby shows to everybody aboard: the host sends the looks inside the roster it already sends.
- What a friend needs to come in stands under the picture, each line with its button beside it. The oficio and the look go side by side, and so do starting and closing, with a picture before their words.

## Impact

- Specs: `ui-shell` ("The lobby's raft"), `coop-networking` ("Looks in the lobby").
- Code: `LobbyScreen`, a new `LobbyCrew` (the picture) and `CrewLooks` (the looks as dealt, sent and read), `CoopSession`, `GameShell`. Every node keeps its name.
- Network: no new message and no changed one. The roster gains one key that older copies drop, so both play together.
- Art: `lobby_raft.png`, drawn by `tools/art/lobby.py`. No outside pack.
