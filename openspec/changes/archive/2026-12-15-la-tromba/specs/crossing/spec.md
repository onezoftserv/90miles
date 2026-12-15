## ADDED Requirements

### Requirement: The waterspout
On a crossing that has a squall, a waterspout MAY come down a lane: three tiles wide, called 20 s before it arrives with the side it bears down on. Where it meets the vessel it SHALL take 60 integrity (times the route's hazard factor); a vessel out of its lane SHALL take nothing.

#### Scenario: A lone rider paddles clear
- **GIVEN** one offline player on a raft, a waterspout called on the right
- **WHEN** they paddle left out of its lane before it arrives
- **THEN** the raft takes nothing

#### Scenario: Caught in the column
- **GIVEN** the same raft left in the waterspout's lane
- **WHEN** it arrives
- **THEN** the raft loses 60 integrity times the route's hazard factor
