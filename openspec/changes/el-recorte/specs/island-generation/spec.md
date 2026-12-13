## MODIFIED Requirements

### Requirement: The ramp on islands
An island's consumables and water SHALL thin with its ramp stage: 30% fewer for each stage from stage 1 (island 3), never under a fifth of what the island holds for the party: ×1 at stage 0, then ×0.7 and ×0.4 at stages 1 and 2 (islands 3 and 4), and ×0.2 at stage 3 (island 5) and every later stage (`el-recorte`, 2026-12-13; it was 20% fewer for each stage from stage 1 from `la-sequia`, 20% fewer for each stage past stage 1 with no share floor before that, and `run-bot`'s 10% before that), applied with the per-head factor and rounded half up, never below 1 unit of a kind the island holds. The fifth keeps any island from stage 3 at the same share for every party size: without it four players would be left 2 coconuts of a grove of 5 on island 5 and the single unit a lone player keeps after that. The raft's materials (driftwood, rope, inner tubes) never thin, so every reef keeps the materials for a raft and for mends. On a reef these thinned counts replace the food and seep counts that "Per-head island contents" gives for island 3: a lone player's seep there gives 1 cup, not 2. A creature spawn rule may name a stage from which it spawns one more (`extra_from_stage`): the reef's sharks are 3, and 4 from stage 3 (island 5). With exactly 1 player the same holds. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: Solo reefs thin out
- **GIVEN** a 1-player run whose reef layouts hold a palm grove of 5 coconuts and a seep of 2 cups
- **WHEN** the player reaches islands 3, 4, 5 and 6 (stages 1 to 4)
- **THEN** the coconuts are 4, 2, 1 and 1, the cups 1, 1, 1 and 1, and the driftwood is 8 and the rope 9 on each

#### Scenario: Four players on the last reef
- **GIVEN** a 4-player run on island 6 (stage 4)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts (20 × 0.2) and the seep gives 1 cup (5 × 0.2)

#### Scenario: Four players already at the fifth on island 5
- **GIVEN** a 4-player run on island 5 (stage 3)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts and the seep gives 1 cup, the fifth of their share, not the 2 coconuts that 30% a stage alone would leave (20 × 0.1)

#### Scenario: The fifth holds for a party
- **GIVEN** a 4-player run on an island at ramp stage 5
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts, not the single unit that 30% a stage alone would leave

#### Scenario: One more shark
- **GIVEN** a 1-player run
- **WHEN** the reef's sharks spawn on island 4 and on island 5
- **THEN** there are 3 on island 4 and 4 on island 5
