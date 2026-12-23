## ADDED Requirements

### Requirement: Looks in the lobby
While the lobby is open the host SHALL send everybody aboard how each one looks, a look slot and a pinta per peer, inside the roster and under a key that is no peer, and send it again when somebody picks another look, at most once every 0.25 s. The slots SHALL be the ones the run's spawns will give: the slot kept from the run that ended, otherwise the lowest free one, the host first and then in join order. A client SHALL check every look it receives (a slot from 0 to 3, a valid pinta, a peer in the roster) and drop the rest. A copy of the game that knows nothing of looks still reads the names. Solo sends nothing.

#### Scenario: Three aboard
- **GIVEN** a host with a look of their own and two clients in the lobby
- **WHEN** one client picks another look
- **THEN** all three know the three looks, and when the run begins each player spawns in the slot the lobby showed

#### Scenario: Somebody runs through the looks
- **WHEN** a client picks forty looks in a second
- **THEN** the others receive a handful of rosters and end with the last look picked

#### Scenario: A look that is not one
- **GIVEN** a roster whose looks name slot 99, a text that is no pinta and a peer who is not aboard
- **WHEN** a client reads it
- **THEN** the slot is brought to 3, the text becomes the slot's own look, and the stranger is dropped

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting
- **WHEN** they pick a look
- **THEN** their own lobby shows it and nothing is sent
