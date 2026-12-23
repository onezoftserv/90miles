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

## MODIFIED Requirements

### Requirement: Telling us of a fault
Ajustes SHALL offer "Contar un fallo", from the title and from the run menu. It opens a window with one text, whole and readable: a line for the player's own words, the version, how the run last stood, and the log of this session, of the last one that crashed, if any, and, with no run in this one, of the last that had it. It SHALL be short enough to paste as one comment (16000 letters). "Copiar" SHALL put it on the clipboard. The text SHALL leave the computer only when the player sends it, also in a copy that gives a store what the player won, and the window SHALL say it so: «Con esto podemos arreglarlo. No sale de aquí hasta que tú lo mandes. No lleva tu nombre ni tu dirección.» / "With this we can fix it. It stays here until you send it. Your name and your address are not in it."

#### Scenario: From a run that is stuck
- **GIVEN** exactly 1 player, offline, in a run that will not go on
- **WHEN** they open the run menu, Ajustes and "Contar un fallo", and press "Copiar"
- **THEN** the clipboard holds the version, the run's seed, the island, the day and the hour, and the window says where to paste it

#### Scenario: From the title after a crash
- **GIVEN** a solo run on the second island when the program died
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text holds the log of the session that died, with its seed and its island, before this session's

#### Scenario: The crash was not the last time
- **GIVEN** a solo run that died, and a session after it that closed by itself
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text still holds the log of the session that died

#### Scenario: Played, closed, and told afterwards
- **GIVEN** a solo run left with "Guardar y salir", and the game closed
- **WHEN** the player opens the game again and then "Contar un fallo"
- **THEN** the text says how that run stood on top, and holds its log under "LA ÚLTIMA VEZ QUE JUGASTE"

#### Scenario: A long evening
- **GIVEN** 1 player who has played for 3 hours
- **WHEN** they open "Contar un fallo"
- **THEN** the text is under 16000 letters, with the first lines and the last ones of the log

#### Scenario: Solo, in a store's copy
- **GIVEN** exactly 1 player in a copy with a store, which has been given what they won
- **WHEN** they open "Contar un fallo"
- **THEN** they read that the text stays here until they send it, and nothing of it went anywhere
