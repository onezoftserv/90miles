## ADDED Requirements

### Requirement: The rafts aground
The reef's empty raft and the shipwreck reef's blue raft SHALL be drawn at the cell where they ran aground, flat on the ground, under every find and every player, and SHALL block nobody. Solo: the same.

#### Scenario: Solo, a reef and a shipwreck reef
- **GIVEN** a 1-player reef and a 1-player shipwreck reef, offline
- **WHEN** they are built
- **THEN** the reef draws one empty raft and the shipwreck reef one blue raft, each at its POI's cell

### Requirement: The rescue's mark
About half of the empty rafts SHALL wear an orange cross, decided by the POI and its cell alone, so every peer and every reload draws the same one. The mark SHALL change nothing but the drawing. Solo: the same.

#### Scenario: A peer that has only the island's text
- **GIVEN** a reef the host generated
- **WHEN** a peer builds it from its text
- **THEN** the peer draws the same raft, marked or not

### Requirement: What the empty raft kept
The empty raft SHALL hold an inner tube with a chance of 70% and a plastic jug with a chance of 50%, one at most of each, rolled on dice of their own, so an island's other finds lie where they would without them. Solo: the same chances.

#### Scenario: Nothing else moves
- **GIVEN** a reef whose empty raft rolled its tube
- **WHEN** it is generated without those two rows
- **THEN** every other find lies on the same cell
