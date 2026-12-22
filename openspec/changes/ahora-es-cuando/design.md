## Reference games

- **Don't Starve Together** (wiki: Wetness): the character remarks as the rain soaks them. Borrowed: the player's own voice says it. Rejected: a remark with no consequence in it.
- **DCSS** (`hints.cc`): a hint fires at the moment its situation happens, chosen by the situation. Borrowed: the line goes by what the island has.
- **Brogue CE** and **Shattered Pixel Dungeon** have no weather. Nothing borrowed.

## Decisions

- **At the start, not at the warning.** The forecast already says rain is coming. The patrol leaves as the rain falls, and saying it earlier would send a raft out under its eyes.
- **The cost beside the advice.** Leaving in a squall means its blow lands early in the crossing, so the line says the sea will shake the raft.
- **Each squall says it.** A run has a few, minutes apart, and what the island has changes between them.
- **The sail's line stays silent where the launch waits for the dark** (`LaunchSight.waits_for_dark`), the same rule the launch prompt and the objective row read, so no two lines contradict each other.
- **Not at sea.** The crossing shouts its own squall.
- **Solo.** Drawing only, on each player's own screen, from what that peer already holds.
