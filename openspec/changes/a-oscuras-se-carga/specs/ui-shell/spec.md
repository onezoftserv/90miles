## ADDED Requirements

### Requirement: A load stands still in the dark
In the running game, the island a crossing leads to SHALL be built once the travel fade covers the host's screen, while the riders wait out of play. This is the one thing that waits for a fade, and it SHALL wait 1 s at most, whatever becomes of the fade; a press that skips the fade skips the wait. With no window, the island SHALL load right after the frame in which the crossing ended, as before.

#### Scenario: Alone, landing
- **GIVEN** one offline player whose crossing ends
- **WHEN** the next island is built
- **THEN** the screen is already covered, and the island's line reads on that same fade

#### Scenario: A stuck fade
- **GIVEN** the same crossing's end with a fade that never advances
- **WHEN** a second has passed
- **THEN** the island is built all the same

#### Scenario: Leaving meanwhile
- **GIVEN** a solo player whose screen is getting dark
- **WHEN** the run is left for the title
- **THEN** no island is built

#### Scenario: A host who did not ride
- **GIVEN** a dead host whose party has just crossed
- **WHEN** the next island is due
- **THEN** the host's screen gets dark first, as a rider's does
