## ADDED Requirements

### Requirement: The raft's name and what flies, for everybody
The host SHALL mark the run with the name its raft carries, and every client and joiner SHALL hear it as they hear the run's other flags, in the lobby too. What a player flies SHALL travel as the last part of their look, checked by the host: a part it does not know SHALL be dropped and the rest of the look kept. It SHALL be sent as it is picked, also from a summary still being read or a Recuerdos page still open when the host starts the run. A client SHALL not be able to name the raft. With exactly 1 player, offline, nothing is sent.

#### Scenario: A made-up thing
- **GIVEN** a client that sends a look whose last part names nothing on the list
- **WHEN** the host checks it
- **THEN** the player keeps their body, skin and hair and flies nothing

#### Scenario: Picked while still reading
- **GIVEN** a friend who reads the summary of the last run after the host called everybody to the next lobby
- **WHEN** they buy something to fly, and the host starts the run
- **THEN** it flies on the raft of that run on every screen

#### Scenario: Solo
- **GIVEN** exactly one player offline with a name and a thing on
- **WHEN** the run begins
- **THEN** both are on their raft, with no session and no port
