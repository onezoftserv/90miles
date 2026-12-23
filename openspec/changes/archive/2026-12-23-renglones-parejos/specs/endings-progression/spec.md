## ADDED Requirements

### Requirement: The ending's lines in even rows
A line of an ending's scene that is wider than the caption SHALL break in rows about as long as each other, in the middle of the caption, whose own width does not change.

#### Scenario: Solo, a line a little wider than the caption
- **GIVEN** exactly 1 player, offline, reading the scene of *Solo*
- **WHEN** a line comes that is one word wider than the caption
- **THEN** it stands in two rows about as long as each other, not in a full one over that word

### Requirement: What to press at the ending has a plate of its own
The line at the foot of an ending that says to press SHALL stand on a small dark plate as wide as it is, under the caption and the libreta and clear of both, so that it reads the same over sand, sea and night.

#### Scenario: Solo, landing on light sand
- **GIVEN** exactly 1 player, offline, reading the scene of a landing, whose picture is light sand at the foot
- **WHEN** the caption is up
- **THEN** the line that says to press stands on its plate, in the middle, and touches neither the caption nor the view's edge
