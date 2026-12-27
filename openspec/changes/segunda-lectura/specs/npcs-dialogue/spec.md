## ADDED Requirements

### Requirement: The boatman's going is told as it is
When the boatman leaves with his motor mended, the notice of it SHALL say that he waits out at sea for the tow only while the run still has it. Once a raft has left with it, whoever is still on his island SHALL read that he left with the motor coughing, and no word of a tow or of waiting, in Spanish and in English. It reads the run's own flag, the same on every peer. To a player who never talked to him every notice of his going SHALL speak of a boatman, and not name him. Solo: the lone player leaves with the tow or without it, and while they are on his island it is still there, so they read the first.

#### Scenario: A friend left with the tow
- **GIVEN** a party of two whose first raft left with Yoyo's tow, and a player who stayed on his island
- **WHEN** dusk starts and he leaves
- **THEN** the notice reads "Yoyo salió con el motor tosiendo. El motor se despidió por los dos."

#### Scenario: Solo, with the tow still there
- **GIVEN** one offline player who mended his motor and has not left yet
- **WHEN** dusk starts and he leaves
- **THEN** the notice says that he waits out at sea for the tow

#### Scenario: Solo, never met
- **GIVEN** one offline player who never talked to the boatman of their island
- **WHEN** dusk starts and he rows off
- **THEN** the notice reads "Un lanchero se fue a remo. El motor va con él, de pasajero."
