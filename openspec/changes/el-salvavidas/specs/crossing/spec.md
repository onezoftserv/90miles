## ADDED Requirements

### Requirement: A broken raft's tubes
When a raft breaks during a crossing, the first `wreck_floats` (2) riders in the water who wear no float SHALL cling to its inner tubes until the crossing ends. A clinging rider SHALL swim with the `raft_wreck` float row: keeping up costs half the energy and, with no energy left, drowning takes half the health per second. A rider wearing a float SHALL keep their own and take no tube. Other vessels SHALL leave no tubes.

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
