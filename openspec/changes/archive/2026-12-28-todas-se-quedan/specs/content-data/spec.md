## MODIFIED Requirements

### Requirement: What play asks for is read from disk once
A set of the game's numbers, words or drawings that a script of the game hands out to the others SHALL be read from disk once, when it is first asked for, and kept for as long as the program runs, whether or not anything on the screen holds it. This holds alike for one player offline, a host and a client.

#### Scenario: Alone beside a finished raft
- **WHEN** exactly 1 player, offline, stands beside a finished raft with the HUD on the screen for 20 frames
- **THEN** in none of them are the sea's numbers read from disk

#### Scenario: Nobody holds what was asked for
- **WHEN** any of the shared sets is asked for, let go of and asked for again
- **THEN** the same object is given both times

#### Scenario: A new set of numbers
- **WHEN** the tests look through every script of the game for a function that asks for nothing and gives back what it has just read from disk
- **THEN** they find none
