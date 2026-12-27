## ADDED Requirements

### Requirement: Who opened the locked box
When the locked box opens, whoever opened it SHALL read what the lock did, and every other player on the island SHALL read who opened it, that it was the domino padlock, and whether it was opened without a sound or broken with a noise, each in their own language. A player off the island SHALL read nothing. The message SHALL carry the peer, never the words. Solo: the lone player reads what the lock did.

#### Scenario: A friend dials the code
- **GIVEN** a host and a client, Papo, on the box's island
- **WHEN** Papo sets the right faces
- **THEN** he reads "El candado cedió sin un ruido." and the host reads "Papo abrió una caja con candado de dominó, sin un ruido."

#### Scenario: Solo opens it
- **GIVEN** one offline player at the box
- **WHEN** they set the right faces, or break it
- **THEN** they read "El candado cedió sin un ruido." or "El candado saltó. Lo oyó medio cayo."
