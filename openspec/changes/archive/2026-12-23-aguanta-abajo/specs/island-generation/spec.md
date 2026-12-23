## ADDED Requirements
### Requirement: The dive says how it is done
Whoever swims where a dive would raise a prize or open a hatch SHALL be told which button to hold, or to press once where one press keeps them down (the option, and any touch screen), on the device in use, until a dive has worked on that island. Whoever comes up from there before it gave SHALL be told that they came up too soon; or, when the air ran out, to go down again right over it. Whoever has not the strength a dive starts with SHALL be told to float until they get their breath, in the place of any of these.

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

#### Scenario: Solo, one press
- **GIVEN** one offline player with "Agacharse y correr con un toque" on
- **WHEN** they swim over the engine
- **THEN** the notice says to press the dive button once and stay under

#### Scenario: Solo, worn out
- **GIVEN** one offline player over the engine with 10 of energy or less, or winded
- **WHEN** they swim there, or come up from a dive that raised nothing
- **THEN** the notice says that without strength nobody dives, and to float without swimming

#### Scenario: Solo, out of air
- **GIVEN** one offline player whose dive began to one side of the engine
- **WHEN** the air runs out with nothing raised
- **THEN** the notice says so, and to go down again right over it
