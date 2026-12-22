## MODIFIED Requirements

### Requirement: Island history
The host SHALL keep the run's island history: each island the party has stood on, in order, with its index. The previous island is the last on-graph island before the current one: on island 1 it is island 1, and the secret cay is never it. Islands reached is the highest index reached, so a restart or a second arrival never counts an island twice (Experiencia points included). Every peer counts the same islands reached. The same holds with 1 player. A client that joins or rejoins SHALL get the host's history with the world state and hold it before its island is built (each island and index once, at its latest stay); it takes only indexes of the journey with an id. With exactly 1 player, offline, the history is their own and nothing is sent.

#### Scenario: Counted once
- **GIVEN** a 1-player run captured on island 3, restarted on island 2, and arriving on island 3 again
- **WHEN** the islands reached are counted
- **THEN** they are 3

#### Scenario: Both peers count the same
- **GIVEN** a host and a client whose whole party was captured on the coast cay and restarted the sandbar
- **WHEN** the run ends there
- **THEN** both peers' run summaries show 2 islands reached

#### Scenario: A friend who was not there
- **GIVEN** a party that has stood on the secret cay and sailed on, and passed a fork
- **WHEN** a friend joins, or drops and rejoins, on a later island
- **THEN** their history holds the islands the party stood on: the needle is not offered again, and the libreta inks the island taken at the fork
