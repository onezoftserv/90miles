# Written but never shown review, 2026-12-22

The question: what has been written for the player that the player can never read? Method: every text field of every resource in `game/resources/` checked for code that reads it, and the ones left over looked at one by one.

## Findings, worst first

| # | What happens | Fix |
| --- | --- | --- |
| 1 | Every recipe's description is shown nowhere: at the bench a new name is a gamble with scarce material | `la-ficha-del-banco` |
| 2 | Twenty-four landmarks have descriptions shown nowhere: the freighter, the hotel and the quarry are only drawings | `este-lugar` |
| 3 | The raft works' explanations were shown nowhere | `pa-que-sirve` (raft work review) |

## Left as they are

- **Creatures' descriptions (44).** The album shows the sight line, which says the same more briefly.
- **Places that do not stand** (a beach, a clump of palms): their descriptions are notes for whoever draws them.
- **Routes, people, weather and island chains.** Each already has its own lines on screen (the libreta, the dialogue, the calls); the description is a summary for the editor.

## Numbers set and read by no code

Not text, and not changed here, because they are balance: weather `morale_on_start` (squall -10, hurricane -15), island `noise_multiplier` (caves 2.0), `water_refill_cups` and recipe `skill_xp`. Each is either an effect that was meant and never built, or a field to delete.
