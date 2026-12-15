# Spec Delta

## ADDED Requirements

### Requirement: The cutter's engine follows its pass
While this peer's player rides a crossing with a coast guard cutter, the patrol motor loop SHALL be at the louder of the island's boats and the cutter. The cutter SHALL be silent before its call and in port. Through its call it SHALL rise steadily in dB from the bank's `motor_low_db` to `motor_high_db`, stay there through the sweep, the chase and the ram, and after a pass or a loss fade linearly to silence over the bank's `cutter_fade_s`.

#### Scenario: The call
- **GIVEN** a solo player on the raft out of the coast cay, the cutter called 2 s of its 8 s ago
- **WHEN** the sound is read
- **THEN** the motor is at the dB a quarter of the way from `motor_low_db` to `motor_high_db`

#### Scenario: The light passes
- **GIVEN** the same player tied down as the sweep ends with nobody seen
- **WHEN** 2 s pass
- **THEN** the motor is at half its high level, and 2 s later silent

### Requirement: The cutter's engine is heard from its side
While the cutter is the louder motor, the loop SHALL be heard from the cutter's side (the bank's `cutter_pan`, west left, east right), and from the centre otherwise.

#### Scenario: A cutter from the west
- **GIVEN** a solo player on the raft and a cutter sweeping from the west
- **WHEN** the sound is read in the sweep
- **THEN** the motor is heard at `cutter_pan` to the left, and back in the centre once it has faded

### Requirement: The cutter's loudhailer
Each peer riding the crossing SHALL play the loudhailer once for each line the cutter's loudhailer speaks, the lines the crossing's line window shows: one each `line_s` through the call and the sweep after the riders' call, until the spot or the sweep's end, and the chase's hail `line_s` after the spot. The riders' own lines SHALL never play it. When the ram ends the crossing, each living rider SHALL hear the loudhailer's arrest line and SHALL NOT hear the arrival.

#### Scenario: Ignoring the cutter
- **GIVEN** a solo player standing on the raft through the cutter's pass
- **WHEN** the cutter spots the raft and rams it
- **THEN** the loudhailer played once for each line before the spot, once for the chase's hail and once for the arrest, and the arrival never played

#### Scenario: A crossing first heard mid-sweep
- **GIVEN** a peer that first reads a crossing whose cutter has already called two lines
- **WHEN** the next line starts
- **THEN** the loudhailer plays once, and nothing played for the two older lines

### Requirement: The cutter's siren
Each peer riding the crossing SHALL play the cutter's siren once, from the cutter's side, when the cutter spots the vessel, and SHALL NOT play it on a pass where nobody was seen.

#### Scenario: Host and client
- **GIVEN** a host and a client standing on the raft as the cutter sweeps
- **WHEN** it spots the raft and rams it
- **THEN** each peer heard the siren once and the same number of loudhailer calls

### Requirement: The cutter's sound never changes the crossing
The cutter's sound SHALL write nothing to the crossing, its riders or the session, draw no random number and add no synced property or RPC.

#### Scenario: The same pass with and without sound
- **GIVEN** the same crossing and cutter pass run twice, once with this peer's sound reading it
- **WHEN** both run to the ram
- **THEN** every step's clock, cutter state, riders, positions, captivity, meters and vessel are equal
