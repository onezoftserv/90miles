## ADDED Requirements

### Requirement: Ambient visitors fly off at a noise
An `ambient` creature with a NOISE counter that answers FLEE or REMOVE SHALL leave when a noise on the session's bus reaches it: the creature lies within the noise's radius, and the radius is at least the counter's `min_noise_radius_tiles`. A noise that falls short changes nothing. An `ambient` creature with no such counter never listens. With exactly 1 player it behaves the same.

#### Scenario: Solo songbird and a noise on the raft
- **GIVEN** a 1-player mid crossing at dawn with the songbird and the booby settled on the deck
- **WHEN** a noise of 4 tiles is made at the deck's centre
- **THEN** the songbird leaves and is gone within 5 s, and the booby stays

#### Scenario: Solo songbird and a noise far off
- **GIVEN** a 1-player crossing with the songbird settled on the deck
- **WHEN** a noise of 3 tiles is made 20 tiles from it
- **THEN** it does not hear it and stays

### Requirement: Songbird and booby
The `pajarito` SHALL ride 10% of mid and far crossings that leave at dawn, and the `pajaro_bobo` 15% of mid, far and final crossings; neither rides off the first two islands. Each settles on a corner of the deck, never attacks, steals or touches the vessel, and gives each player who sees it +5 Ánimo once a day. The songbird leaves at a noise that reaches it; the booby leaves once the weather is a squall.

#### Scenario: Solo rider sees both
- **GIVEN** a 1-player mid crossing at dawn with both birds placed
- **WHEN** they settle and the crossing runs on 20 s
- **THEN** the player's Ánimo rose by 10 once, and their health and the raft's integrity are unchanged

#### Scenario: Solo booby in a squall
- **GIVEN** a 1-player crossing with the booby settled on the deck and the player carrying food
- **WHEN** a squall starts
- **THEN** the booby leaves within 5 s, and the player's food, health and the raft's integrity are unchanged
