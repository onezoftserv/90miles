## ADDED Requirements

### Requirement: Lightning at sea
A squall of a crossing SHALL bring lightning on every peer: the first bolt falls as the blow lands, the next about every 5 s, none after the blow. Each spot is marked 1.5 s ahead. While the sail is set a bolt falls on the mast: it burns the sail as the blow rips it, and takes 20 health from each rider aboard within a tile of the mast who is neither crouched nor tied down. Otherwise it falls in the water, 4 to 7 tiles off, and harms nobody. The host decides. Solo: the same, with nothing sent.

#### Scenario: Solo, a sail left set
- **GIVEN** one offline rider standing at the mast of a raft at 100 with its sail set, in a warned squall
- **WHEN** the blow lands
- **THEN** the mast is marked 1.5 s before, the bolt takes 20 health, the sail is lost and the raft is at 60: the squall's 30 and one rip

#### Scenario: Solo, a sail lowered
- **GIVEN** the same raft with its sail lowered before the blow
- **WHEN** the squall passes
- **THEN** every bolt falls in the water, the sail is kept and nobody is struck

#### Scenario: A sail raised inside the blow
- **GIVEN** a lowered sail set again while the squall still blows
- **WHEN** the next bolt is marked
- **THEN** it falls on the mast and burns the sail

#### Scenario: A client aboard
- **GIVEN** a host and a client on one raft with the sail set
- **WHEN** the bolt falls
- **THEN** the client draws the same mark and the same bolt on its own mast, and harms nobody itself
