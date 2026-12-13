## MODIFIED Requirements

### Requirement: The ramp on islands
An island's consumables and water SHALL thin with its ramp stage: 20% fewer for each stage from stage 1 (island 3), never under a fifth of what the island holds for the party: ×1 at stage 0, then ×0.8, ×0.6, ×0.4 and ×0.2 at stages 1 to 4 (islands 3 to 6), and ×0.2 at any later stage (`la-sequia`, 2026-12-12; it was 20% fewer for each stage past stage 1 with no share floor, and `run-bot`'s 10% before that), applied with the per-head factor and rounded half up, never below 1 unit of a kind the island holds. The fifth keeps any island past stage 4 at the same share for every party size: without it four players would be left the single unit a lone player keeps. The raft's materials (driftwood, rope, inner tubes) never thin, so every reef keeps the materials for a raft and for mends. A creature spawn rule may name a stage from which it spawns one more (`extra_from_stage`): the reef's sharks are 3, and 4 from stage 3 (island 5). With exactly 1 player the same holds. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: Solo reefs thin out
- **GIVEN** a 1-player run whose reef layouts hold a palm grove of 5 coconuts and a seep of 2 cups
- **WHEN** the player reaches islands 3, 4, 5 and 6 (stages 1 to 4)
- **THEN** the coconuts are 4, 3, 2 and 1, the cups 2, 1, 1 and 1, and the driftwood is 8 and the rope 9 on each

#### Scenario: Four players on the last reef
- **GIVEN** a 4-player run on island 6 (stage 4)
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts (20 × 0.2) and the seep gives 1 cup (5 × 0.2)

#### Scenario: The fifth holds for a party
- **GIVEN** a 4-player run on an island at ramp stage 5
- **WHEN** the island is laid
- **THEN** a grove of 5 holds 4 coconuts, not the single unit that 20% a stage alone would leave (20 × 0)

#### Scenario: One more shark
- **GIVEN** a 1-player run
- **WHEN** the reef's sharks spawn on island 4 and on island 5
- **THEN** there are 3 on island 4 and 4 on island 5

### Requirement: Consumables per extra player
An island's consumables (coconuts and food pick-ups) SHALL be laid at ×(1 + 1.0 per extra living, connected player): ×2 for two, ×3 for three, ×4 for four, a full share a head (`party_tuning.tres` `consumable_per_extra_player`; it was 0.8 from tuning-pass-2 until `la-sequia`, 2026-12-12, whose thinner reefs left four careful players dead of hunger in half their runs at 0.8, and 0.6 before tuning-pass-2). This replaces the 0.6 in la-travesia "Per head"; the seep's cups, the raft's extra inputs, the rounding, the floor and the thinning by stage are unchanged. One player gets the base numbers. (Changes docs/GAME_DESIGN.md §10 "Co-op rules".)

#### Scenario: A grove of 5
- **GIVEN** a layout whose palms hold 5 coconuts
- **WHEN** it is laid for 1, 2, 3 and 4 players at stage 0
- **THEN** the palms hold 5, 10, 15 and 20

#### Scenario: Solo is untouched
- **GIVEN** a 1-player run, offline
- **WHEN** any island is laid
- **THEN** it holds what it held before this change
