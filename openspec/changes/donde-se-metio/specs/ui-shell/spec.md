## MODIFIED Requirements

### Requirement: Teammate state word
In co-op, a teammate's row SHALL end with one state word, the first that applies: "Muerto" when dead, "Desconectado" while disconnected with their body waiting, "Caído" when downed, "Preso" while the coast guard has them, on the island or rowed away (followed by the seconds left, "Preso 54 s", while they wait to be set ashore again), "Sin señal" while silent (coop-networking "A silent teammate is said"), "Descansa" while they lie down to rest (not at the dominoes table), else none. "Desconectado", "Sin señal" and "Descansa" are grey. Every peer, a later joiner included, reads the same word for a teammate. Solo has no teammate rows.

#### Scenario: A dropped teammate on a client
- **GIVEN** a host and two clients, Dayana and Papo, in a run
- **WHEN** Papo's client disconnects
- **THEN** Papo's row reads "Desconectado" on the host's HUD and on Dayana's, not "Caído"

#### Scenario: A late joiner sees the same word
- **GIVEN** Papo's client disconnected and his body waits on the sandbar
- **WHEN** another client joins the run during his 90 s
- **THEN** Papo's row on the joiner's HUD reads "Desconectado"

#### Scenario: Back from a drop
- **GIVEN** Papo's client disconnected and Dayana's HUD shows his row as "Desconectado"
- **WHEN** Papo joins again within 90 s from the same install
- **THEN** Papo's row on Dayana's HUD and on the host's shows no state word, and if his meters had him downed it reads "Caído"

#### Scenario: Dead comes first
- **GIVEN** Papo's client disconnected and his body waits
- **WHEN** his meters kill him before he is removed
- **THEN** his row reads "Muerto" on every peer

#### Scenario: Solo has no rows
- **GIVEN** a solo run, offline
- **WHEN** the HUD is shown
- **THEN** there is no teammate row and no state word anywhere

#### Scenario: A silent teammate
- **GIVEN** Papo's connection still open
- **WHEN** nothing has come from his game for 2 seconds
- **THEN** his row reads "Sin señal" on every other player's HUD until he is heard or given up

#### Scenario: A teammate lies down
- **GIVEN** a host and a client on an island
- **WHEN** the client's player lies down to rest, then gets up
- **THEN** their row on the host reads "Descansa", then nothing

#### Scenario: A friend rowed away
- **GIVEN** a host and a client on an island, and the coast guard has just rowed the client's player away
- **WHEN** the host looks at the crew list
- **THEN** the client's row reads "Preso" and the seconds until they are set ashore again, in the alert red, and nothing once they are back
