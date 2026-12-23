## MODIFIED Requirements

### Requirement: Trying the lock
A tap on a closed box SHALL open the dial panel for the player who tapped, its dials drawn as faces of dominoes with their pips, the one in hand in the ring. Setting the dials is an intent: the host checks that the player is alive, standing and within the table's reach, that the guess has the lock's shape and that the player's last try was at least the table's gap ago, then scores it and answers that player alone with how many faces are in place and how many are in the code but out of place. A guess equal to the code SHALL open the box on every peer and make no noise. One offline player opens it alone, with the clue or from the scores.

#### Scenario: Solo dials what the note says
- **GIVEN** one offline player who read the clue
- **WHEN** they set the three faces it names
- **THEN** the box is open, its contents lie at it and no noise was made

#### Scenario: A wrong try is scored
- **GIVEN** a code of the one, the two and the three
- **WHEN** a player tries the one, the three and the six
- **THEN** they are told 1 in place and 1 out of place, and the box stays shut

#### Scenario: A client's try
- **GIVEN** a host and a client by the box
- **WHEN** the client sets the right code
- **THEN** the host opens the box and both peers see it open

#### Scenario: From out of reach
- **GIVEN** a player 6 tiles from the box
- **WHEN** their peer sends a try
- **THEN** the host ignores it
