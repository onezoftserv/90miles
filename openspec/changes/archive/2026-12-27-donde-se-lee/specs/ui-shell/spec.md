## ADDED Requirements

### Requirement: Under cover where the sea stays out
As the hurricane comes in, the player's own line SHALL say that they are under cover only where the cell will go on sheltering them: under a roof, or in a dry pit or a house's back room that the surge does not take. Whoever stands in one that the surge will take SHALL hear the line of whoever is in the open, which sends them inside.

#### Scenario: Solo in a pit on the beach
- **GIVEN** one player, offline, in a pit dug two rings from the sea on the storm key
- **WHEN** the hurricane comes in
- **THEN** they tell themselves to get inside, and do not say that they are under cover

#### Scenario: Solo in a pit in the scrub
- **GIVEN** one player, offline, in a pit that the surge does not reach
- **WHEN** the hurricane comes in
- **THEN** they say that they are under cover and on time

#### Scenario: A roof on the shore
- **GIVEN** a player under a roof within the rings of the surge
- **WHEN** the hurricane comes in
- **THEN** they say that they are under cover: the water comes in and the roof stays
