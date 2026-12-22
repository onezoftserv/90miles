## ADDED Requirements

### Requirement: A heavy find already at the site
When a player presses at an unfinished build site or raft job to put in what they have, every heavy find it still needs that lies within a hold's reach of it, in nobody's hands or in the presser's, SHALL go in too, the nearest first, as that player's deposit. It SHALL wait for that press, and a find in another player's hands SHALL stay there. One offline player needs nobody else for it.

#### Scenario: Solo, the motor was there first
- **GIVEN** one offline player with two ropes who dragged an outboard up to the built raft and then opened *Motor en la popa*
- **WHEN** they press at the job
- **THEN** the ropes and the motor are in and the work has started; a second motor out of reach and a drum beside the first stay where they lie

#### Scenario: Solo, a launch lays it back
- **GIVEN** a job that took a motor with a press
- **WHEN** the job ends unfinished
- **THEN** the motor lies by the raft again

#### Scenario: Somebody else's hands
- **GIVEN** two players at the job, one of them holding the motor it needs
- **WHEN** the other presses
- **THEN** the motor stays in its carrier's hands

#### Scenario: A client's press
- **GIVEN** a host and a client, and an outboard lying by the raft before its job is opened
- **WHEN** the client, with the ropes, presses at the job
- **THEN** the job has all it needs on both peers and the motor is gone from both
