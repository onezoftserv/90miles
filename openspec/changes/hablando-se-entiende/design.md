## Context

`se-corrio-la-bola` gave the companions a moment to speak without being asked, a keeper that says who and when, and a window with room for a joke. Its news runs out: an ordinary run brings four or five topics. The minutes in between are for this.

## Decisions

- **D1. One exchange for each pair, not one for each person.** A line that only Dayana could say to Papo is worth more than ten anybody could say to anybody. Ten people make forty-five pairs, and a run with three companions uses three of them.
- **D2. Two lines and no more.** The first is a set-up and the second the joke. It fits between two steps of what the player is doing, and nobody has to stop to read a scene.
- **D3. The exchange lives with whoever opens.** The state `con_<other>` in the opener's talk holds both lines, the second with the other's `speaker_id`; the window opens over the head of whoever the line belongs to. A new companion is ten more states in its own file, with no script change.
- **D4. News first, then talk.** The same keeper, the same gap of a hundred seconds and the same rule for who goes first (whoever has spoken least), so companions never talk over each other or twice as often as before.
- **D5. Not again until it is forgotten.** The profile keeps the last six hundred lines heard. While it holds this exchange, a player with those same two companions gets the silence of before: a joke told twice is worse than none. When nobody near has it new, the keeper tries another pair.
- **D6. Nobody jokes over a loss.** When the party loses a player or a companion, there are no exchanges until the next island; news of the loss still comes, a minute later. The exchange under way is cut short.
- **D7. The answer needs somebody to give it.** If either of the two has gone, hidden or fallen in the water in those seconds, the answer is not said.
- **D8. Every loss gets its minute.** The keeper only looked at the flags "somebody died", which the first death sets, so a second one was chatted over, and so was a landing without somebody the sea took. It now keeps who they have already been quiet for: whoever is not on that list is a loss, and one at sea waits for the beach. A friend who drowned and lands with the others is no loss: they are there.
- **D9. Said over the head, told to everybody.** The window opens on the screen of every player on the island, near or not, so the news is old for all of them. Marking only those near made a companion say it again to each one who walked up.

## Reference games

- Don't Starve Together (wiki "Quotes" and "Wilson" pages, for how speech is arranged, as noted in `meter-voices`): characters speak over their heads about what they see and never to each other. The gap this fills. Borrowed: the short line over the head.
- DCSS (`dat/database/monspeak.txt`, noted in `el-galleguito`): speech by speaker and situation, one side only. Borrowed: data and no script. Rejected: the chance each turn.
- Brogue CE: allies follow and fight in silence. Rejected.
- Shattered Pixel Dungeon: nobody joins the hero for the way. Nothing to borrow.

No code or text was taken from any of them.

## Risks

- Reading two windows while something is chasing: a frightened or hiding companion does not talk, and the exchange teaches nothing a player has to know.
- In a party where one player has heard it and another has not, it is told: the new ears win.
