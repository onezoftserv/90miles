# Spec Delta

## ADDED Requirements

### Requirement: Consumables per extra player
An island's consumables (coconuts and food pick-ups) SHALL be laid at ×(1 + 0.8 per extra living, connected player): ×1.8 for two, ×2.6 for three, ×3.4 for four (`party_tuning.tres` `consumable_per_extra_player`; it was 0.6 until tuning-pass-2, which left four players under half their thirst on four islands of six). This replaces the 0.6 in la-travesia "Per head"; the seep's cups, the raft's extra inputs, the rounding, the floor and the thinning by stage are unchanged. One player gets the base numbers.

#### Scenario: A grove of 5
- **GIVEN** a layout whose palms hold 5 coconuts
- **WHEN** it is laid for 1, 2, 3 and 4 players at stage 0
- **THEN** the palms hold 5, 9, 13 and 17

#### Scenario: Solo is untouched
- **GIVEN** a 1-player run, offline
- **WHEN** any island is laid
- **THEN** it holds what it held before this change
