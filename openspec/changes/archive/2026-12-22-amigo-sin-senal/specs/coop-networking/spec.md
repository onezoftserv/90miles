## ADDED Requirements

### Requirement: A silent teammate is said
When the host has heard nothing from a client for 2 seconds and has not given it up as disconnected, every peer SHALL hold that player as silent, and every other player's notice row SHALL say once that their signal is gone, and once that it is back when they are heard again. Solo has no client, so nobody is ever silent.

#### Scenario: A friend's line stops and comes back
- **GIVEN** Yuni hosting, Dayana and Papo in a run
- **WHEN** nothing arrives from Papo's game for more than 2 seconds, and then it does
- **THEN** Yuni and Dayana read "Se fue la señal de Papo." within a few seconds, and then "Volvió la señal de Papo."

#### Scenario: Given up
- **GIVEN** Papo held as silent
- **WHEN** his connection is given up
- **THEN** he is held as disconnected, not silent, and no row says that he is back

#### Scenario: Back before the drop was noticed
- **GIVEN** Papo's game crashed and he is held as silent
- **WHEN** he joins again before his old connection is given up
- **THEN** the others read once that his signal is back

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play
- **THEN** they are never silent and the line never shows

### Requirement: A client's sign of life
Every client in a run SHALL give the host a sign of life several times a second whatever its player is doing, except while it waits for a silent host. Solo sends none.

#### Scenario: Downed, not silent
- **WHEN** Papo lies downed for longer than 2 seconds with his connection working
- **THEN** nobody holds him as silent
