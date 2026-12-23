## ADDED Requirements

### Requirement: Another copy of the same version
When somebody knocks with another build of the version the host has, the lobby SHALL tell whoever hosts, in every copy of the game and on a phone too: «Alguien quiso entrar con otra copia de la misma versión. Que cada cual actualice el juego donde lo consiguió.» / "Somebody tried to come in with another copy of the same version. Everybody should update the game, wherever they got it." It SHALL speak of no zip: friends with the copy of Steam, the one of the page and the one of a phone play together. Alone, with exactly 1 player and no lobby, nobody knocks and it is never seen.

#### Scenario: Two kinds of copy
- **GIVEN** a host with the Windows copy and a friend with the Steam copy of a later build of the same version
- **WHEN** the friend asks to join
- **THEN** the host reads that everybody should update the game wherever they got it

#### Scenario: Solo
- **GIVEN** exactly 1 player who picks "Jugar a solas"
- **WHEN** they play a run
- **THEN** no lobby opens and nothing is said of copies
