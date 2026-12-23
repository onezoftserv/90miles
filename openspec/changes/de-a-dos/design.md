# Design: de-a-dos

## References
`reference/` was not cloned for this change. Shattered Pixel Dungeon, Brogue CE and DCSS are played alone, so none of them shares out work or lifts a friend. Don't Starve Together (`docs/REFERENCE_DST.md`) leaves who does what to the players and their talk; rejected here because one of the two may never have played, and may have no voice chat.

## Decisions
- **D1, the errands are dealt once, on landing.** The order with the shortest walks in all, water counted as 4 steps, out of at most 24. Dealt again as people walk, a row would change under whoever is following it. The first island is laid while the party is still in the lobby, so the deal waits for somebody to stand on it.
- **D2, the places travel with the party.** The raft site already tells clients its party; the order goes in the same message, so a joiner gets both or neither, and no screen works it out alone.
- **D3, one goes.** With four, all of them running to one friend leaves the raft alone. With two it is always the other one.
- **D4, it stands in the goal row.** That is where a new player looks for what to do. The prompt over the friend stays as it was.
- **D5, after the hurricane.** Under a storm coming in, its own goal comes first.

## Not done
- The guest's leave box says "Los demás siguen" to one of two. Another open change rewrites those lines; the wording was passed on to it.
