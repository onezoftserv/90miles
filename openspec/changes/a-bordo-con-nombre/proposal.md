## Why

Two friends cross on one raft, and the row tells each of them what happened to the other as if it were theirs, or tells them nothing. A swell takes Yadira, and whoever held on reads a joke about their hair. "Lookout at the bow" does not say who. A bite sends to the stern somebody with no line, and the fish Yadira loses is "not yours, that one" to both. Whoever fishes her pliers out does not know whose they are. The navigator climbs back dripping, and the dry friend reads "back on course, dripping wet". And whoever comes back in the middle of a crossing is told "We hit a rock!" about rocks that went by before.

Every peer already holds who it was: nothing new is sent.

## What Changes

- Whoever is aboard reads who fell in and what to do, in place of the joke about how they held on themselves; with a danger on the row, once it has gone and if the friend is still in the water.
- The watch at the bow has a name for whoever is not the lookout.
- A bite sends to the stern only who can take the line; a lost fish and a parted line are told as whoever's they were.
- The prompt over a thing that fell from a friend's hands says whose it is.
- "Back on course, dripping wet" is for the navigator who fell, for whoever is alone, or for anybody else who was in the water while nobody held the course; whoever is still in it reads neither.
- Whoever comes back to a crossing is not told rocks, refloats and falls of before.

The words, each peer's in its own language:

| When | Spanish | English |
| --- | --- | --- |
| a friend falls in | ¡%s 'tá en el agua! Arrímate y dale la mano. | %s is in the water! Get close and pull them in. |
| a friend at the bow | %s de vigía en la proa: se ve más lejos. | %s is on lookout at the bow: everybody sees farther. |
| a bite, with no line | ¡Picó algo en el cordel de popa! | Something's biting on the stern line! |
| a friend loses the fish | Se le soltó a %s. | It got away from %s. |
| a friend's line parts | ¡A %s se le partió el nylon! | %s's line parted! |
| a friend's thing, afloat | {cosa} de {nombre} | {nombre}'s {cosa} |

A player alone reads every line as before, but for one word of English: a raft with a name that comes apart asks for "pieces of driftwood", as one with no name does already.

## Capabilities

### Modified Capabilities

- `crossing`: "Falling in", "The lookout's earlier warnings", "Stern line", "What the sea takes has a name", "Overshoot warning line", "Crossing play state on every peer".

## Impact

- Code: `CrossingHud`, `Crossing.restore`, `CrossingTroll`, `CrossingDrift.line_for`, `CrossingSwell.outcome_line`, `AdriftPoint.prompt_target`; the words in `crossing_text.tres`, `troll_tuning.tres` and `overboard_tuning.tres`.
- No rule of the game changes, nothing new is sent and nothing new is saved.
