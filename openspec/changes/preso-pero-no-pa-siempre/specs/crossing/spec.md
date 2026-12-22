## MODIFIED Requirements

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

#### Scenario: A capture after a ram is staged where it happens
- **GIVEN** a host and a client, one rammed while the other was ashore
- **WHEN** a squad on the island captures the other, leaving nobody free
- **THEN** La captura plays before the island and its boat, not the sea and the cutter

### Requirement: A broken raft's tubes
When a raft breaks during a crossing, the first `wreck_floats` (2) riders in the water who wear no float SHALL cling to its inner tubes until the crossing ends, a rider who drops and rejoins included. A clinging rider SHALL swim with the `raft_wreck` float row: keeping up costs half the energy and, with no energy left, drowning takes half the health per second. A rider wearing a float SHALL keep their own and take no tube. Other vessels SHALL leave no tubes.

#### Scenario: Solo, the lone rider clings
- GIVEN a 1-player run on a raft, offline
- WHEN a rock breaks the raft and the player is thrown in
- THEN the player clings to a tube and keeping up costs half the energy it would without one

#### Scenario: Solo, out of energy on the tube
- GIVEN a 1-player run whose player clings to a broken raft's tube with 0 energy
- WHEN 2 s pass
- THEN the player loses half the health a swimmer without a tube loses

#### Scenario: Four riders, two tubes
- GIVEN a 4-player run on a raft
- WHEN the raft breaks
- THEN the first two riders in rider order cling and the other two swim plain

#### Scenario: A rider rejoins
- GIVEN a host and a client, both clinging to a broken raft's tubes
- WHEN the client drops and rejoins before the crossing ends
- THEN they still cling to their tube
