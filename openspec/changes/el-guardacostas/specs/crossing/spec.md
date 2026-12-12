# Spec Delta

## ADDED Requirements

### Requirement: The cutter closes the coast
The host SHALL add one cutter beat to the plan of a crossing that closes an act its tuning lists (the coast), in a window no other beat shares, clear of a squall's blow. When no window fits, no cutter SHALL come, and if a squall was the reason the riders SHALL be told the cutter stayed in port.

#### Scenario: The crossing out of the coast meets the cutter
- **GIVEN** a party on the coast cay, the last island of act 1
- **WHEN** it launches for the first reef
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window

#### Scenario: Other crossings do not
- **GIVEN** a party on the sandbar or on a reef inside act 2
- **WHEN** it launches
- **THEN** the plan holds no cutter beat

### Requirement: The cutter's sweep
The riders SHALL be warned when the crossing starts and again before the sweep, by the cutter's light and its loudhailer. During the sweep, a beam SHALL swing from the cutter's side to just past the vessel's line. The vessel SHALL be spotted after its lit time only while a rider aboard is untied and out of the water.

#### Scenario: A lone rider ties down
- **GIVEN** one offline player on the raft, tied down before the sweep
- **WHEN** the beam passes over the raft
- **THEN** the raft is not spotted and the crossing goes on

#### Scenario: A lone rider paddles to the dark side
- **GIVEN** one offline player paddling to the side away from the cutter, past the beam's reach
- **WHEN** the sweep runs
- **THEN** the raft is never lit and is not spotted

### Requirement: The cutter's chase and ram
A spotted vessel SHALL be chased for the chase time, and then rammed unless it is on the dark side, past the beam's reach. A ram SHALL capture every living rider and end the crossing as caught, and the existing capture rules SHALL decide the rest: La captura, then a release or a restart of the previous island with nothing beached.

#### Scenario: A lone rider who ignores it is sent back
- **GIVEN** one offline player standing aboard while the beam sweeps
- **WHEN** they do nothing
- **THEN** they are captured, the crossing ends caught, and La captura plays

#### Scenario: Spotted, but gone into the dark
- **GIVEN** a spotted raft
- **WHEN** a rider paddles it to the dark side before the chase ends
- **THEN** the cutter loses it and the crossing goes on

### Requirement: The cutter on every peer
The cutter's phase, lit time, spot time and outcome SHALL travel in the crossing's play state. Every peer SHALL draw the beam from the beat and the crossing clock. A malformed state SHALL change nothing.

#### Scenario: A client sees the chase
- **GIVEN** a host whose cutter spotted the raft
- **WHEN** a client applies the host's play state
- **THEN** the client's cutter is chasing, with the same spot time
