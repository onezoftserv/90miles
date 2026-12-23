## MODIFIED Requirements

### Requirement: A silent host is said
When a client has heard nothing from the host about its own player for 2 seconds, its player SHALL stand still, sending no intents, and its notice row SHALL say that the signal with the host is cut, not whose fault it is, for as long as that lasts. When the host is heard again the player SHALL move again and the row SHALL say once that the signal is back. The host shows nothing, and solo has no host to wait for.

#### Scenario: The line stops and comes back
- **GIVEN** Papo walking on his client in a run Yuni hosts
- **WHEN** nothing arrives from Yuni's game for more than 2 seconds, and then it does
- **THEN** Papo's player stands and his row says the signal is gone, and then he walks again and the row says it is back, while Yuni's row says nothing

#### Scenario: A short gap
- **WHEN** nothing arrives for 1 second
- **THEN** Papo's player walks on and the row says nothing

#### Scenario: Solo
- **GIVEN** one offline player
- **WHEN** they play
- **THEN** their player never waits and the line never shows
