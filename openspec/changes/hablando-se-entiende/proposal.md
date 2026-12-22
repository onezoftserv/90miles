## Why

A run can have up to three companions, and in all the game no two of them ever say a word to each other: Dayana never asks about Tomás's heart, and El Chino never asks Tania to leave him out of the blog. They answer the player one at a time and walk in silence. It is where a player on their tenth run would expect something new, because the party is different every time, and it is where Cubans laugh best at their troubles: at each other.

## What Changes

- Each pair of the ten companions has an exchange: one says a line and the other answers. Forty-five exchanges, ninety lines, in Spanish and English.
- Ashore, when two companions stand together near a player and nobody has news to tell, one of them opens and the other answers a few seconds later, each in the small window over their own head. An exchange is told once a run, and not again to a player who heard it in an earlier one.
- Nobody jokes on an island where the party has just lost somebody, nor in the hurricane.
- Tania's talk no longer stops at "the patrol boat is not coming": when there is time, a line of small talk follows.

## Capabilities

### New Capabilities

### Modified Capabilities
- `npcs-dialogue`: "Two companions talk" added; "Word gets round" corrected (every loss gets its quiet minute, and what is said over a head is told to everybody on the island).

## Impact

`game/scripts/npc/news_keeper.gd`, `npc_talk.gd`, `companion_keeper.gd`, `run_snapshot.gd`, and the ten companions' `*_talk.tres`. Words only: no meter, price, route, favour or creature changes.
