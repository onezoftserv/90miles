## ADDED Requirements

### Requirement: A strike is seen when it is let go
When a creature's windup comes to 1, every peer SHALL draw its strike at once, the warning gone and the bite or the claws on their way, though the host may hold the harm for a friend's line (creatures-ai "A dodge counts on every line"). An animal that runs in to bite (the feral dog, the barracuda) SHALL stay at the end of its warning until it runs, and a bird that waits for a fish (the pelican, the frigatebird) until it dives. A strike held for a line SHALL play its picture and its snap once, both as it is let go. The drawing SHALL never write the creature. One offline player sees a strike and its harm together.

#### Scenario: The strike shows before its harm on a slow line
- **GIVEN** a moray whose `windup` has come to 1 at a client 0.2 s of line away
- **WHEN** it is drawn on any peer in those 0.2 s
- **THEN** no warning shows, its jaws go out at the player, and its `windup` is still 1

#### Scenario: A dog that waits for a friend's line
- **GIVEN** a feral dog whose `windup` has come to 1 and that has not sprung yet
- **WHEN** it is drawn
- **THEN** it is still low and drawn back, and never stands up before it springs

#### Scenario: A shark that waits for a friend's line
- **GIVEN** a reef shark that has come to a swimming client and holds its strike 0.2 s for their line
- **WHEN** it is drawn on any peer from there until it has swum off
- **THEN** its jaws snap once, as it arrives, and its warning is gone

#### Scenario: A crocodile that waits for a friend's line
- **GIVEN** a crocodile whose `windup` has come to 1 at a client 0.2 s of line away
- **WHEN** it lunges on any peer
- **THEN** its jaws are at their widest and its snap is heard with that frame, as with nobody to wait for

#### Scenario: Solo, a pelican over a line in the water
- **GIVEN** one offline player fishing, and a pelican that has watched for longer than its warning takes
- **WHEN** it is drawn before a fish has bitten
- **THEN** its red mark still shows

#### Scenario: Solo, a raid crab
- **GIVEN** one offline player and a raid crab whose windup ends
- **WHEN** it strikes
- **THEN** its claws come down on the frame of the harm
