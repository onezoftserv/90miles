## MODIFIED Requirements

### Requirement: Lines that answer the run
An arrival line SHALL answer what the peer already holds, in this order: a teammate who died since the last line (the `mourning` pool; written for each new death, fond and with a laugh in it, as at a Cuban wake, never at the death itself, never a name or a count); else a beached raft under 50 integrity (the `worn` pool, at most once a run); else an arrival at night (the `night` pool, at most once a run); else the stop's own line.

#### Scenario: Solo never mourns
- GIVEN a 1-player offline run
- WHEN the player arrives on any island
- THEN no `mourning` line is written, and the line is the stop's own, the worn one or the night one

#### Scenario: A teammate died on the last island
- GIVEN a 2-player run in which one player died on island 2
- WHEN the survivor arrives on island 3
- THEN the survivor's line is from the `mourning` pool, and the line on island 4 is not, unless another player died

### Requirement: The libreta's words
Every libreta text SHALL be handwritten, Spanish first with an English line beside it that keeps key slang, in the Cuban spoken voice (CLAUDE.md "Writing and dialogue"): the promise in the second person, the lines in the balsero's first person. No text names or quotes a real person, laughs at a death, shows a count of the dead, retells a specific incident or names a brand or a song (docs/LORE.md). Every promise SHALL be at most 180 characters and wrap to at most 8 lines of the card; every other line at most 125 characters and 5 lines. A data test holds all of them to it.

#### Scenario: One player reads any line
- GIVEN any line of `libreta_lines.tres`
- WHEN it is shown on the card or the sandbar note in Spanish or English to a 1-player game
- THEN it is not empty in either language and fits the card without being cut
