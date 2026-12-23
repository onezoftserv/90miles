## ADDED Requirements

### Requirement: Every rider reads the rescue prompts
On a crossing every peer SHALL turn on, on its own screen, the climb point and the pull handle of each swimmer by the rule the host applies ("Rescue timing on the crossing"), from the state the host sent and the bodies it draws: so the local player's prompt says how to climb aboard while they swim within reach of an intact vessel, and to pull a swimmer in, by name and before any other job, while they are aboard within reach of one. Nothing is sent for it and the host still decides. With exactly 1 player, offline, the prompt of the way back aboard is the same.

#### Scenario: A joiner in the water
- **GIVEN** a host and a client on one raft, and the client's player in the water beside it
- **WHEN** the client's prompt is read
- **THEN** it is "[E] Subir a la balsa"

#### Scenario: A joiner aboard
- **GIVEN** the client's player aboard, the host's in the water within reach, and a leak open at each end of the deck
- **WHEN** the client's prompt is read
- **THEN** it is "[E] Jalar a " and the host player's name

#### Scenario: No deck to climb
- **GIVEN** the client's player in the water and the raft broken
- **THEN** no climb point and no pull handle is on for the client

#### Scenario: Alone
- **GIVEN** a solo crossing, offline, with exactly 1 player, in the water beside the raft
- **THEN** the prompt is "[E] Subir a la balsa"
