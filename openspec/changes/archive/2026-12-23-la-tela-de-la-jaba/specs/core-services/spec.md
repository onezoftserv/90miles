## ADDED Requirements

### Requirement: Going on keeps what a bundle of the bag left
Going on with a run SHALL count as still the player's the cloth or the empty cooler left by a bundle brought in the bag and opened by hand, as long as one is still about, and SHALL NOT give any of them twice. In a party it SHALL go to the player whose bag held the bundle. The same holds with exactly 1 player, offline.

#### Scenario: A jaba and a cooler opened by hand
- **GIVEN** a solo player who landed with a full jaba and a cooler in the bag and opened both
- **WHEN** they close the game and go on, once or twice
- **THEN** what was tied up in them, the cloth and the empty cooler are there, each once

#### Scenario: A cloth already used
- **GIVEN** a solo player who opened the jaba and used up its cloth
- **WHEN** they close the game and go on
- **THEN** there is no cloth from it

#### Scenario: A cloth set down
- **GIVEN** a solo player who opened the jaba and set its cloth on the ground
- **WHEN** they close the game and go on
- **THEN** they have that cloth once

#### Scenario: One in the bag and one in the cajón
- **GIVEN** a solo player or a host alone with a jaba opened out of the bag and another out of the cajón
- **WHEN** they close the game and go on
- **THEN** there are two cloths

#### Scenario: A guest who came back
- **GIVEN** a guest aboard again with a jaba opened and a host with a jaba still sealed
- **WHEN** the host goes on with the party
- **THEN** the guest gets the one cloth and the host gets none
