## ADDED Requirements

### Requirement: The co-op run may outpace the clock
The co-op full run MAY play several game seconds in a real second (`--speed`), and SHALL then simulate the same physics steps of 1/60 of a game second, hold the clients to the host's rate limits in game time, count its own pauses in simulated game time, and end a wait as too long only when its limit has passed both in game time and in real time. Its programs SHALL draw no more than 60 frames a game second. The deadline of the whole run stays in real time.

#### Scenario: Double speed
- **WHEN** the co-op full run plays seed 1 with four players at `--speed=2`
- **THEN** each physics step still simulates 1/60 s, every check and comparison of the run is made, and the run ends in about half the time

#### Scenario: A machine that cannot keep up
- **WHEN** a program's machine is too slow for the speed asked
- **THEN** its game runs slower than asked, and no pause or time limit of the run ends before its game time has been simulated

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** this does not apply; the run bot's whole solo runs cover it
