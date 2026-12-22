## Why

The game was played as a friend who had just joined, by somebody who had read nothing (2026-12-22). Two things stopped them in the lobby:

- Both players had pressed Enter at "¿Cómo te llamas?", which offers "Balsero". The lobby read "Balsero (anfitrión)" and "Balsero", and in the run every row, bubble and "Dar" prompt named the same person. With three aboard, one of them disconnected, nobody could say who.
- The lobby opened with "Salir" selected. The Enter that connects, pressed once more, took the friend straight out again.

## What Changes

- A name somebody aboard already has gets the first free number: "Balsero 2". The first one to have it keeps it as it is.
- A client's lobby opens with its own trade selected, not the way out.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: names aboard are told apart.
- `ui-shell`: what a client's lobby has selected when it opens.

## Impact

`CoopSession`, `LobbyScreen`. The name kept in the settings never changes, and neither does anything else a player keeps. Solo: one player, nobody to share a name with.
