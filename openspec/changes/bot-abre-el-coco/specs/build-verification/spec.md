## ADDED Requirements

### Requirement: The run bot stands a friend up with what it can open
The run bot SHALL use on a fallen friend only an item whose conditions it meets. When the only thing it carries that revives needs a tool that a standing teammate holds, it SHALL first take that tool by the game's hand-over. With exactly 1 player, offline, there is nobody to stand up and the bot's own work SHALL go on.

#### Scenario: A closed coconut and a teammate's knife
- **GIVEN** three bots, one on the ground, one with a coconut and one with a knife
- **WHEN** the one with the coconut goes to help
- **THEN** it takes the knife first and the friend stands up

#### Scenario: No blade in the party
- **GIVEN** two bots, one on the ground, the other with a coconut and a bag of water
- **WHEN** it helps
- **THEN** it uses the water and keeps the coconut

#### Scenario: One player
- **GIVEN** one bot alone, offline, with a coconut
- **WHEN** it chooses what to do
- **THEN** it helps nobody and goes on with its own work
