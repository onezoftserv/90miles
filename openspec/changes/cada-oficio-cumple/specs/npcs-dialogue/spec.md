## MODIFIED Requirements

### Requirement: Starting their motor
Their favour SHALL be paid by a player talking to them again with a Mecánico or Papo in the party, or with four nails, which are taken only when there is neither. The Mecánico MAY be any player on their feet on the island, not only the one who talks; one who is down or dead does not count. As they ask for it, the nails the island and the party are short of four SHALL be laid on dry ground within 12 tiles of them (`only_short`, "What a favour lays"), and their ask SHALL say that nails turn up about there. It SHALL give that player the two tubes and 10 Ánimo, mend their raft, end the argument and put them in the credits of every ending with an arrival.

#### Scenario: A lone player with four nails
- **GIVEN** one offline player who is no Mecánico and carries four nails
- **WHEN** they talk to them again
- **THEN** the nails go, they have two tubes and 10 more Ánimo, and the raft is whole

#### Scenario: A lone Mecánico
- **GIVEN** one offline Mecánico
- **WHEN** they talk to them again
- **THEN** the motor starts and no nail is taken

#### Scenario: A lone player on an island with no nails
- **GIVEN** one offline player who is no Mecánico, with empty hands, on an island with no nails where the crew stand
- **WHEN** the crew ask for a mechanic or four nails
- **THEN** four nails lie within a walk of the crew, and handing them over starts the motor

#### Scenario: A lone Mecánico finds no gift
- **GIVEN** one offline Mecánico on an island with no nails
- **WHEN** the crew ask
- **THEN** no nail is laid

#### Scenario: A Mecánico beside the one who talks
- **GIVEN** a party of two on that island, the host with four nails and no trade of motors, the client a Mecánico
- **WHEN** the host talks to them again
- **THEN** the motor starts and the host keeps the four nails
