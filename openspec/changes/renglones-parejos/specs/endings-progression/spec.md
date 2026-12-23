## ADDED Requirements

### Requirement: The ending's lines in even rows
A line of an ending's scene that is wider than the caption SHALL break in rows about as long as each other, in the middle of the caption, whose own width does not change.

#### Scenario: Solo, a line a little wider than the caption
- **GIVEN** exactly 1 player, offline, reading the scene of *Solo*
- **WHEN** a line comes that is one word wider than the caption
- **THEN** it stands in two rows about as long as each other, not in a full one over that word
