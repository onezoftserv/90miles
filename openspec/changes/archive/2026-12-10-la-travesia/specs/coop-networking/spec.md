## MODIFIED Requirements

### Requirement: Difficulty scaling
Difficulty SHALL be counted from the living, connected players when each island is set up (`CoopSession.island_difficulty`); dropped and dead players do not count. What an island holds and what the raft asks scale per head (island-generation "Per-head island contents" and "The raft's cost per head"): consumables (coconuts and food pick-ups) are the layout's units × (1 + 0.6 per player past the first), rounded half up (×1, ×1.6, ×2.2, ×2.8); a water pick-up gives 1 more cup per player past the first; the raft asks 2 more driftwood and 1 more rope per player past the first, and an island with a raft site holds that many more. The numbers are in `party_tuning.tres`. This replaces "resource spawn rates multiply by 0.8 per player beyond the first", which nothing read. The patrol count still adds 1 per 2 such players, rounded down, from the patrol boat's creature data (`party_extra_count_every_n_players`). A player who joins later brings their share at once, and nothing is taken back on that island when a player dies or drops. One player (solo, or the last survivor of a party) gets the layout's own units, the raft's base cost and +0 patrols. Solo uses the same base numbers as co-op; there is no separate solo tuning. The secret cay (secret-cay) is never scaled: its handmade contents are the same for 1–4 players and it has no patrols.

#### Scenario: Three players
- **GIVEN** a session with 3 players
- **WHEN** an island with a raft site is set up
- **THEN** its consumables are ×2.2, rounded half up, a seep of 2 cups gives 4, the raft asks 10 driftwood, 2 inner tubes and 5 rope, and the patrol count is +1

#### Scenario: Solo island
- **GIVEN** a solo session, offline, with exactly 1 player
- **WHEN** an island is set up
- **THEN** it holds the layout's own units, the raft asks 6 driftwood, 2 inner tubes and 3 rope, and the patrol count is unchanged

#### Scenario: Last survivor of four
- **GIVEN** a 4-player run in which 3 players are dead
- **WHEN** the next island is set up
- **THEN** it holds the layout's own units, the raft asks its base cost, and the patrol count is unchanged

#### Scenario: A player joins later
- **GIVEN** a host alone on an island laid for 1 player
- **WHEN** a second player joins
- **THEN** the island gains that player's share at once and the raft asks 8 driftwood, 2 inner tubes and 4 rope

#### Scenario: The cay is not scaled
- **GIVEN** a session with 4 players
- **WHEN** the secret cay is set up
- **THEN** it holds the same pick-ups, palms and coconuts as for one player, and no patrol
