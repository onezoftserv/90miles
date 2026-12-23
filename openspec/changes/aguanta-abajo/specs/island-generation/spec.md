## ADDED Requirements
### Requirement: The dive says how it is done
Whoever swims where a dive would raise a prize or open a hatch SHALL be told which button to hold, on the device in use, until a dive has worked on that island. Whoever comes up from there before it gave SHALL be told that they came up too soon.

#### Scenario: Solo, over the engine
- **GIVEN** one offline player who swims over the outboard in the freighter's engine room
- **WHEN** they have made no dive yet
- **THEN** the notice says to hold the dive button and stay under, once and not every frame

#### Scenario: Solo, a tap
- **GIVEN** the same player
- **WHEN** they come up after half a second
- **THEN** nothing is counted and the notice says they came up too soon

#### Scenario: Solo, they know how
- **GIVEN** one offline player who has opened a yacht's hatch
- **WHEN** they swim over the next one
- **THEN** the notice does not explain the dive again
