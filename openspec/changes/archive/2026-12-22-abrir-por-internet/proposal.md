# Proposal: abrir-por-internet

## Why
A friend in another house can only get in once the host has opened a UDP port on their router by hand and looked up their public address. Few players can do that. Most home routers will do both when a program asks. The owner approved it on 2026-12-22: one press, never without it, and closed when the game ends.

## What Changes
- The invitation window ("Desde otra casa", "Invitar") gets "Abrir por internet". It asks the router to let the game's port in, writes the address in its place and leaves "Copiar invitación" ready.
- The port closes when the host presses "Cerrar por internet", leaves the game or quits.
- When the router cannot do it the window says why, and the steps by hand stay.
- The network layer gets `RouterPort`, offered by a backend whose friends need a port.

## Capabilities

### Modified Capabilities
- `ui-shell`: "Opening the game to the internet".
- `net-platform`: "Opening the router's port".

## Impact
`game/scripts/net/` (router_port, enet_backend, net_backend), `net_manager.gd` (the backend is told when the game quits), `invite_screen`, English menu lines, tests. Solo and clients are unchanged. No outside service is asked: only the router of the host's own house.
