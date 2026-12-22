## ADDED Requirements

### Requirement: Drift trap in the wind
A drift trap whose data drifts with the wind SHALL be carried the way the weather carries loose things, at up to twice its pace and twice its leash, and never out of the water. Solo: the same.

#### Scenario: Solo, the trade wind
- **GIVEN** a man o' war in the shallows of a 1-player reef
- **WHEN** the trade wind blows for 12 s
- **THEN** it is more than 2 tiles downwind of where it was, still in the water

### Requirement: Drift trap on the sand
When the tide leaves its cell dry, a drift trap SHALL stay where it is, lie still, and sting whoever steps on it unless they wear what its data names (tire sandals), with its retreat time between stings. When the water comes back it SHALL drift again. Solo: the same.

#### Scenario: Solo, a bare foot
- **GIVEN** a man o' war the tide left on the sand
- **WHEN** the only player steps on it barefoot
- **THEN** they take its damage and are stung, once in 6 s

#### Scenario: Tire sandals
- **GIVEN** the same one
- **WHEN** a player wearing tire sandals steps on it
- **THEN** nothing happens
