## Why

A careful player alone who is caught on the first sandbar has lost the run, and does not know it yet. Unless a Médico or a Maestro in good spirits talks the captain round, the capture gives the island back as it was on the first day and the player as they were at the worst moment: no raft, thirst about 50, energy about 18. The coconuts run out before a second raft does. In the run bot's tables 16 of 16 careful solo runs caught there ended in thirst some twelve minutes later. A capture should hurt, and leave something to play for.

## What Changes

- **Sent back, you have been through the station.** When `la_captura` sends the party back to the previous island, each living player has drunk and eaten there (thirst at least 70, hunger at least 50) and carries the station cook's jabita, two milordos and a compote. These are the numbers a friend who is rowed away and set ashore already has (`sin-gasolina`).
- **It is said.** On the beach each player reads what the station gave them.
- **It still hurts.** The raft, the fire sources, the hours and the energy are gone as before.
- **Nobody lives off it.** Caught again on the same visit, the player never left the beach and is given nothing; a new jabita needs a new crossing, so another raft.
- Solo: this is mostly for one player alone, whose first capture is always the whole party's.

## Impact

- Specs: `guardacostas-stealth` ("Capture outcome").
- Code: `capture_scene.gd`, `sin_gasolina.gd`, `sin_gasolina_tuning.gd`, `run_hud.gd`. One message from the host to the clients.
- Balance: see `design.md`.
