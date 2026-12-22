# build-verification

## ADDED Requirements

### Requirement: One press between two programs
The project SHALL have a check, run by hand, that plays a host and a client as two programs with one press instead of a hold and gamepad events: each drags the other's downed player, each carries a heavy find, each fishes from the raft, and the client's line stops in the middle of a hold for a few seconds and for good. It can be played over a line that delays and loses messages. With 1 player the same holds are covered by the unit tests.

#### Scenario: On a bad line
- **GIVEN** a line with 80 ms, 30 ms of jitter and 2 % loss
- **WHEN** the check is played
- **THEN** every press holds as long as its work, on both peers, and what the dropped client dragged is free

### Requirement: A run by gamepad alone
The project SHALL have a check, run by hand, that plays a whole run with exactly 1 player, offline, from a first launch to the title again, with gamepad events and nothing else and with the comfort options turned on in their own window. It opens and closes the windows of a run, and it says each time a button did not do what the prompt or the window promised.

#### Scenario: From the first launch
- **GIVEN** an install with no settings
- **WHEN** the check is played
- **THEN** it writes a name, turns the options on, crosses the islands and comes back to the title, and its report lists what got in the way
