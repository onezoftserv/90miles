## ADDED Requirements

### Requirement: The norte at sea
The host SHALL roll a crossing at the ramp stage of the island it leaves plus the stages of that island's norte level at the launch (`norte_tuning.tres` `crossing_stages`, one entry per level, never falling; 0 at level 0), so every per-stage step of "The ramp at sea" applies to the sum: the length (still never past the cap), the beat weights, the shark chance and the swell chance. The final crossing keeps its length rule and takes the rest. The level is read from the sky when the crossing is launched; a session without a sky rolls the island's own stage. A client never rolls. With exactly 1 player the same holds.

#### Scenario: Leaving the first reef at level 1
- **GIVEN** a solo raft crossing (60-90 s at stage 0) launched from island 3 (stage 1) at norte level 1, whose stages are 2
- **WHEN** the host rolls the crossing
- **THEN** it is rolled at stage 3: its length is within 84-114 s, the weights are flotsam 0.50, rock 0.21 and debris 0.29, and the shark chance is 0.8

#### Scenario: A calm launch
- **GIVEN** a raft launched at norte level 0
- **WHEN** the host rolls the crossing
- **THEN** it is rolled at the island's own stage, as before this change
