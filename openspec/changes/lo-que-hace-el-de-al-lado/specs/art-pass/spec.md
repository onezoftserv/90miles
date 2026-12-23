## ADDED Requirements

### Requirement: Speech bubbles keep clear of the marks beside them
A speech bubble that would be drawn where a mark over another player stands (a hold ring, an open or closed eye, a rope) SHALL go up until it is clear of it, by 28 px at most; where that is not enough it keeps its usual place over its speaker. The mark does not move. Each peer does this for its own screen. With exactly 1 player nobody is beside them and the bubble stands where it always did.

#### Scenario: A friend climbs aboard beside a speaker
- **GIVEN** a run with exactly 1 player, offline, and a hold ring set 10 px beside them at the height of their bubble's last row
- **WHEN** the player says a line
- **THEN** the plate stands above the ring, still over the player

#### Scenario: Somebody farther up the picture
- **GIVEN** the same run with the ring 16 px higher
- **WHEN** the player says a line
- **THEN** the plate keeps its usual place
