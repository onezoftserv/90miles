## MODIFIED Requirements

### Requirement: The bottle's wreck
When the party is owed a wreck (crossing "Bottle with a note"), the host SHALL lay it on the next island that loads and has room: on a free sand cell reachable on foot, at least the buried caches' minimum walk from the first landing cell and clear of everything that stands on the island and of its buried caches, picked from the run's seed and the island's index. The wreck is the tuning's heavy find and pick-ups laid beside that cell after the island is furnished (never while it is built), so every peer and every late joiner gets them through their own keepers. The host tells every peer in the run the wreck's island (journey index and layout) and cell, and a joiner once its island has loaded; a peer applies only an index of 1 or more and a cell inside the map. On the wreck's island every peer draws a pole with a rag at the cell, and each peer's libreta writes once, a few seconds after landing, which way the pole lies from the landing (north, south, east or west). An island that loads again gets its wreck again on the same cell; another layout under the same index, such as the secret cay reached from it, gets none. An island with no such cell gets none and the wreck stays owed. Solo: one offline player finds the pole, the heavy find and the pick-ups, and nothing is sent.

#### Scenario: Solo lands on the wreck's island
- **GIVEN** a solo run offline that fished a bottle out
- **WHEN** the party reaches the next island
- **THEN** a pole stands on a sand cell at least 8 tiles of walking from the landing, the heavy find and the pick-ups lie within a tile and a half of it, the libreta says which way it is, and no message was sent

#### Scenario: A malformed message
- **GIVEN** a client's keeper
- **WHEN** it is told of a wreck on island 0 or at a cell off the map
- **THEN** it keeps no wreck

#### Scenario: On to the secret cay
- **GIVEN** a solo run offline on the wreck's island
- **WHEN** the party leaves it for the secret cay
- **THEN** the cay has no pole, no heavy find and no pick-ups of the wreck
