## ADDED Requirements

### Requirement: Water tips where they can be done
The tip about the solar still and the one about the rain catcher SHALL be said only while the player stands on ground that takes one, and the still's SHALL NOT be said while a squall is on its way. A tip held back waits and is said once it can be done, if it is still due. The same with exactly 1 player, offline.

#### Scenario: Solo on the buoy
- **GIVEN** exactly 1 offline player on the steel buoy, thirsty, with a plastic sheet and a jug, by day
- **WHEN** any time passes
- **THEN** they never say how to set up a still

#### Scenario: Solo, rain on its way
- **GIVEN** the same player on sand, with a squall announced
- **WHEN** it is called off
- **THEN** the tip is said then, and not before
