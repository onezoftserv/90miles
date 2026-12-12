## ADDED Requirements

### Requirement: The nailon at the landing
Every journey island from island 3 on (the reefs) SHALL lay a nailon on walkable land within 6 tiles of the landing and never within a tile of the raft's site: 1 for one player and 1 more per extra player, as a party grows. It is picked up at once, with no hold. It is laid after everything else with its own dice from the island's seed, so nothing else on the island moves, and it never comes back. The sandbar, the coast cay and the secret cay lay none.

#### Scenario: Solo finds one nailon on each reef
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** island 3 is built for seeds 1 to 5, and islands 4 to 6 for seeds 1 and 2
- **THEN** each holds exactly 1 nailon, on land a player can walk to within 6 tiles of the landing, and islands 1 and 2 hold none

#### Scenario: A party of four finds four
- **GIVEN** a reef built for four players
- **THEN** it holds 4 nailons near the landing, on 4 different cells

#### Scenario: Nothing else moves
- **WHEN** a reef is built with and without the nailon step for the same seed
- **THEN** every other pick-up, palm and terrain cell is the same
