## ADDED Requirements

### Requirement: Gear in the flotsam
The crossing's flotsam table SHALL include the fuel drum (`bidon`), the dry blackout lamp (`chismosa_seca`) and the flare (`flare`), appended after the twelve pieces it held before so that no earlier piece changes its index, each at weight 0.25. A rider or swimmer takes one as any flotsam item (crossing "Flotsam"). A solo rider takes them alone.

#### Scenario: Solo takes a drifting flare
- **GIVEN** a 1-player raft crossing with the raft on the line and a flare in lane 3 at 40 s
- **WHEN** the player stands at the raft's east edge and holds interact on it as it passes
- **THEN** the take prompt names the flare and the player carries one more flare

#### Scenario: The old pieces keep their indexes
- **GIVEN** the standard crossing tuning
- **WHEN** its flotsam table is read
- **THEN** pieces 0 to 11 are the coconut, driftwood, rope, plastic jug, cloth, inner tube, plank, bottle, hardwood, castaway, tangled turtle and shoal, and pieces 12 to 14 are the drum, the dry lamp and the flare
