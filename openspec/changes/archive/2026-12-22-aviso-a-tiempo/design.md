## Decisions

- **D1. One number, worked out by the host.** Clients know which statuses are on and their times, but not each dose's drain. The host adds them up and syncs whole points, so the message goes out only when the number moves.
- **D2. It is a dark part of the fill, not a second bar.** What stays bright is what the player keeps if they do nothing. The bright red part on the other side of the fill still means health already lost.
- **D3. The strength line is 30 energy:** a fall costs 10, and under 20 a swimmer is the sharks' first choice. A test ties it to those two numbers. It warns and never refuses: leaving tired in a squall can be the right call.
- **D4. No daytime sight on the open beach.** The review asked for it on 2026-11-22 because the patrol, the squad and the capture were never met in normal play. Since then came the launch seen by day, vigilance that rises with the days, the cutter after a seen launch, the dawn patrol, squads that see by day, smoke and noise. A boat that also spots anyone on the sand by day would tax walking, the one thing a player does all day, and there is no counterplay but standing in the scrub.

## References

- **Shattered Pixel Dungeon** (`Char.java`, `incomingDOT`; `HealthBar.java`): the health bar shades the damage over time still to come. Borrowed.
- **DCSS** (`player.cc`, `poison_survival`; `output.cc`): the HP bar colours the share poison will take. Borrowed.
- **Brogue CE** (`Sidebar`, `printProgressBar`): a poisoned creature's bar turns colour and shows no amount. Rejected: the amount is the useful part.
- **Don't Starve Together** (wiki "Health"): arrows on the badge show the direction of a drain, not its size; our trend marks already do that.
