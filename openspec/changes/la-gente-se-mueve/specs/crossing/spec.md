## MODIFIED Requirements

### Requirement: Crossing play state on every peer
The host SHALL send each peer that has the crossing the vessel's lateral position and speed, who paddles and on which side, its open leaks, the flotsam taken and by whom, and the shark passes shooed, on change and with each resync; a joiner gets them in the snapshot. What was already settled (the bottle fished out, an encounter taken or lost) SHALL travel with the crossing time it happened at, so a joiner or a rider who comes back knows it and is told none of it as new: no line shows again after its time, and the bottle's note does not open again. Clients show what they receive and decide none of it; hazards and flotsam move by the plan and the received position. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client sees the host paddle
- **GIVEN** a host and a client riding a raft on the line
- **WHEN** the host holds the west paddle for 2 s
- **THEN** the client's screen shows the raft 3 tiles west of the line and the hazards and flotsam beside it where the host has them

#### Scenario: A client sees a leak plugged
- **GIVEN** a host and a client riding a raft with one open leak
- **WHEN** the client holds interact on the leak for 2 s
- **THEN** the host plugs it and both peers show it plugged

#### Scenario: Solo sends nothing
- **GIVEN** a 1-player run, offline, whose player paddles, plugs a leak, takes a coconut and shoos the shark
- **WHEN** the crossing runs to its end
- **THEN** every change applied and nothing was sent to anyone

#### Scenario: A rider comes back to old news
- **GIVEN** a client who fished the bottle out and pulled the castaway aboard, read the note and both lines, and dropped
- **WHEN** they come back to the same crossing after the lines' time
- **THEN** their crossing knows both were taken, the note stays shut and neither line shows

#### Scenario: Solo reads each line once
- **GIVEN** a 1-player crossing, offline, whose player pulls the castaway aboard
- **WHEN** the line's time is over
- **THEN** it never shows again

#### Scenario: The oar is seen
- **GIVEN** a host and a client riding a raft, the client's rider at the west paddle
- **WHEN** the client holds it
- **THEN** both peers draw that rider rowing with an oar over the west side, and with their hands free when they let go

#### Scenario: A solo rider rows
- **GIVEN** a 1-player raft crossing, offline
- **WHEN** the player holds the east paddle and then the west one
- **THEN** they are drawn rowing over the east side and then over the west side, four frames a stroke
