## ADDED Requirements

### Requirement: What play asks for is read from disk once
A set of the game's numbers, words or drawings that is asked for while the game is played SHALL be read from disk once and kept for as long as the program runs, whether or not anything on the screen holds it. A set that only whoever is made with one asks for, and holds from then on, MAY be left to them. This holds alike for one player offline, a host and a client.

#### Scenario: Alone beside a finished raft
- **WHEN** exactly 1 player, offline, stands beside a finished raft with the HUD on the screen for 20 frames
- **THEN** in none of them are the sea's numbers read from disk

#### Scenario: Nobody holds what was asked for
- **WHEN** the sea's numbers, its words, the voices or the gestures are asked for, let go of and asked for again
- **THEN** the same object is given both times

#### Scenario: A new set of numbers
- **WHEN** the tests look through every set the game's scripts offer
- **THEN** each one is kept, or is on the list of those held by who asks
