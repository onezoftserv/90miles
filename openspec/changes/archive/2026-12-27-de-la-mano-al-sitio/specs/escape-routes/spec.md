## MODIFIED Requirements

### Requirement: Raft jobs are shared
A mend or a fitting SHALL be one job on the raft at a time, started by any player at the raft's work point. Its frame SHALL stand where the finished thing will: the locker's and the stove's in their own places beside the raft, a deck fitting's on the deck at its foot, and any other's (a mend, the sail, the outboard) at the work point; it is worked from anywhere along the raft, from the work point and from the frame. Any player deposits its inputs from their own inventory, progress is shared and shown to every peer, and work advances only while at least one player works it and every input is in. A client's start, deposit and work are intents the host applies. With exactly 1 player, that player does all of it.

#### Scenario: Two players pool a mend
- **GIVEN** a 2-player run whose raft is beached at 50 of 100, the host's player carrying 1 driftwood and the client's 1 rope
- **WHEN** the host's player starts a mend, both deposit and the client's player works it for 10 s
- **THEN** the raft is at 85 of 100 on both peers

#### Scenario: One job at a time
- **GIVEN** a 1-player run whose raft has an unfinished mend
- **WHEN** the player asks for the toldo
- **THEN** no second job starts until the mend is finished

#### Scenario: Nobody working
- **GIVEN** a raft whose mend has every input in and half its work done
- **WHEN** no player works it for 30 s
- **THEN** its progress is still half

#### Scenario: Solo, the locker is where it was built
- **GIVEN** a 1-player run whose player lays the locker's job
- **WHEN** they finish it
- **THEN** the locker stands where the frame stood, and the dust opens there
