## ADDED Requirements

### Requirement: A found page of a chain variant
A found page MAY name a chain variant. It SHALL be laid only on an island that is that variant, by the rules of "A found page"; any other island neither gets it nor counts toward its islands. *La lista de Caridad* and Caridad's letter lie so by the keeper's house of the dark lighthouse, once a run each. Solo and co-op are the same.

#### Scenario: Solo on the dark lighthouse
- **GIVEN** a 1-player run, offline, landing on the dark lighthouse
- **WHEN** the island has loaded
- **THEN** one list and one letter lie within 4 cells of the keeper's house

#### Scenario: The standard lighthouse has neither
- **GIVEN** a 1-player run, offline, landing on the standard lighthouse key
- **WHEN** the island has loaded
- **THEN** no list and no letter lie on it

### Requirement: Pick-up effects with conditions
An effect that an item applies when it is picked up SHALL land only while its own conditions hold for the player who took it, whatever the effect's kind. An effect with no conditions always lands. Solo: the same for one player.

#### Scenario: A letter found, not given
- **GIVEN** one offline player and Caridad's letter on the ground, `caridad_carta` not set
- **WHEN** the player picks it up
- **THEN** `caridad_carta_hallada` is set

#### Scenario: A letter given and put down
- **GIVEN** one offline player who had the letter from Caridad's hand (`caridad_carta` set) and put it down
- **WHEN** the player picks it up again
- **THEN** `caridad_carta_hallada` is not set
