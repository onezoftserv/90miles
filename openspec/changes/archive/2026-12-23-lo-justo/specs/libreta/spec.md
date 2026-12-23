## MODIFIED Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look, as wide as its words and the sign note's 240 px at most, centred; under the objective row with its top at y 44 ashore, in the sign note's place while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres` as (run seed + the player's look slot) modulo the pool's size, so the same seed gives the same promise and the players of one co-op run each get a different one. The pool SHALL hold 16 promises, each with its answer for the landing. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press dismisses it and still reaches the game, and it gives way when the player opens a sign note. The promise is not one of the libreta's island lines.

#### Scenario: Solo run opens on the promise
- GIVEN a 1-player offline run with run seed 3
- WHEN the run starts
- THEN the card shows the promise of seed 3 for that player's slot under "Día 1 · Milla 0", the tree is not paused and the HUD takes input

#### Scenario: Solo, the same seed again
- GIVEN a 1-player offline run with run seed 11 that is abandoned
- WHEN a new 1-player run starts with seed 11
- THEN it opens on the same promise

#### Scenario: Four slots, four promises
- GIVEN one run seed
- WHEN the promise is picked for slots 0, 1, 2 and 3 (with 1 player, slot 0 alone is drawn)
- THEN the four promises are different

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, laughs at a death, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). Every promise SHALL be at most 180 characters and wrap to at most 7 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

#### Scenario: One player reads any line
- GIVEN any line of `libreta_lines.tres`
- WHEN it is shown on the card or the sandbar note in Spanish or English to a 1-player game
- THEN it is not empty in either language and fits the card without being cut
