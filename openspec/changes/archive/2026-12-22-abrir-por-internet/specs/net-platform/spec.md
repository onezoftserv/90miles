## ADDED Requirements

### Requirement: Opening the router's port
On the host's word, the ENet backend SHALL ask the house's router over UPnP to let in the UDP port the host listens on, and no other, without stopping the game while it answers. It is opened for two hours and renewed while the game hosts, or for good on a router that knows no other way. An outside port that another computer has SHALL be left to it and the next ones tried. A router without a public address opens nothing. The port SHALL be closed when the host says so, leaves the session or quits the game, even when the router was still answering. Solo, clients and hosts who did not ask never speak to the router.

#### Scenario: Closed with the game, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting with the port open in the router
- **WHEN** they leave the game
- **THEN** the router no longer lets the port in

#### Scenario: Closed before the router answered
- **WHEN** the host opens and closes at once
- **THEN** nothing is left open once the router has answered

#### Scenario: A port already taken
- **GIVEN** another computer of the house has 7780 and 7781 open
- **WHEN** a host on port 7780 opens the game
- **THEN** the router lets 7782 in to the host's 7780, and the others keep theirs

#### Scenario: Solo asks nothing
- **WHEN** one offline player plays a run
- **THEN** no router is asked anything
