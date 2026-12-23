## ADDED Requirements

### Requirement: Another copy of the same version
When somebody knocks whose copy says the version the host has and holds another game, the lobby SHALL tell whoever hosts, in every copy of the game and on a phone too: «Alguien quiso entrar con otra copia de la misma versión. Que cada cual actualice el juego donde lo consiguió.» / "Somebody tried to come in with another copy of the same version. Everybody should update the game, wherever they got it." It SHALL speak of no zip: friends with the copy of Steam, the one of the page and the one of a phone play together. Alone, with exactly 1 player and no lobby, nobody knocks and it is never seen.

#### Scenario: The same number, another game inside
- **GIVEN** a host with the Windows copy and a friend whose copy says the same version but holds another game (run from the source, or changed by somebody)
- **WHEN** the friend asks to join
- **THEN** the host reads that everybody should update the game wherever they got it

#### Scenario: A later build
- **GIVEN** a host with the Windows copy 1.5.1700 and a friend with the Steam copy 1.5.1712, and neither names the other
- **WHEN** the friend asks to join
- **THEN** the host reads the line with the two versions, as today ("Who knocked at the lobby")

#### Scenario: Solo
- **GIVEN** exactly 1 player who picks "Jugar a solas"
- **WHEN** they play a run
- **THEN** no lobby opens and nothing is said of copies

### Requirement: What the report says of itself
The window of «Contar un fallo» SHALL say, in every copy of the game, that the report stays on this computer until the player sends it: «Con esto podemos arreglarlo. No sale de aquí hasta que tú lo mandes. No lleva tu nombre ni tu dirección.» / "With this we can fix it. It stays here until you send it. Your name and your address are not in it." It SHALL not say that the game sends nothing, which a store's copy does with what the player won. The same with exactly 1 player, offline.

#### Scenario: Solo, a fault told
- **GIVEN** exactly 1 player in a copy with a store
- **WHEN** they open «Contar un fallo»
- **THEN** they read that the report stays here until they send it, and nothing of it was sent
