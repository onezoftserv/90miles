# Design: no-ha-pasado

## References
`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS have one clock and one player, so none of this comes up in them. Don't Starve Together (`docs/REFERENCE_DST.md`) also runs its seasons and hours on the server and lets clients count between messages; nothing is borrowed beyond that shape, which we already have.

## Decisions
- **D1, a moment ahead is kept, not undone.** The host sends its sky on every change and every 10 s. Between messages each client counts alone, so it is a little ahead or behind. Behind is harmless: the host's change arrives. Ahead was not: the client went back. `WeatherCycle.follow` keeps the client's own change when the host's state is the same change up to `AHEAD_S` (3 s) away. `WorldSky` does the same with the hours, so no friend sees two dawns. Rejected: a client that never starts a weather by itself, for the storm would come in a line's delay late on every friend's screen, and never while the line is stopped.
- **D2, a storm that is still warned has not passed.** Beyond 3 s the client is put right, storm and all. `HurricaneKeeper` then reads the sky: with its storm pending again, this is not the end.
- **D3, the arrow follows the goal while the goal is a roof.** The roof is the one the goal's line names (`Objective.Goal.cell`). Under cover, or with only a pit to dig, there is no arrow: pointing at the raft invites people out. Everywhere else it stays the raft's arrow.
- **D4, looks by player id.** `CoopSession.looks_away` holds each away player's slot; the join turns it into the `carried_looks` a rematch already uses, so the lobby's raft shows it too. A newcomer may take the place of somebody away, as before; whoever then comes back gets a free one.
- **D5, closing first.** `IslandTravel` marks the island's routes before it takes anything down, because the hurricane clears the sky as it goes.

## Not done
The night together ran at 5x and not 20x in the four windows: this machine drew 6 frames a second, and the engine takes at most 8 steps a frame. From 25 frames a second on it is whole.
