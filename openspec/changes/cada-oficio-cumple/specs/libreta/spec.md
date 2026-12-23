## MODIFIED Requirements

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, laughs at a death, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). A line written on reaching an island or land SHALL be true whatever the player came in (a raft, a boat, a board, a turtle, or swimming): only the lines for a worn raft, picked with that raft on the beach, name it. Every promise SHALL be at most 180 characters and wrap to at most 8 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

#### Scenario: One player reads any line
- GIVEN any line of `libreta_lines.tres`
- WHEN it is shown on the card or the sandbar note in Spanish or English to a 1-player game
- THEN it is not empty in either language and fits the card without being cut

#### Scenario: Solo, in on the board
- **GIVEN** one offline player who reaches island 4 lying on the board
- **WHEN** the libreta writes any of that stop's lines, a night's, a death's or a landing's
- **THEN** the line names no raft and no oar
