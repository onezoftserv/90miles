## ADDED Requirements

### Requirement: A call waits for the picture
A call said while the shell's fade covers this peer's picture SHALL start its time when the picture is back, or 3 s after it was said, whichever comes first. A call said with a clear picture is timed as ever. Solo: the same.

#### Scenario: The greeting on the next shore
- **GIVEN** 1 player landing beside other balseros, with the picture still dark
- **WHEN** they call out and the picture comes back 2.3 s later
- **THEN** the call can be read for its whole 3 s

#### Scenario: Asleep
- **GIVEN** 1 player asleep, with the picture dark
- **WHEN** a call is said and 7 s go by
- **THEN** it is gone and waking shows no old call
