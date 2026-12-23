## ADDED Requirements

### Requirement: A phone that leaves says so
A phone whose game is about to be stopped by a call or another app SHALL say so to its party before it falls silent, and SHALL say when it is back. A friend's player SHALL then be treated as a dropped one at once, for 180 s, and every other peer SHALL read that they are on the phone, and that they are back. A player alone SHALL notice nothing of this.

#### Scenario: A friend is called
- **GIVEN** a run with a host and two friends, one of them on a phone
- **WHEN** that phone goes to a call of a minute
- **THEN** the other two read that they are on the phone, creatures leave their body alone, and after the call they are in the same body and it is said that they are back

#### Scenario: One player
- **GIVEN** exactly 1 player on a phone, with no network
- **WHEN** a call of ten minutes comes and goes
- **THEN** the run is where it was, with no window and nobody down

### Requirement: The run waits for the host's phone
When the phone that leaves is the host's, every other peer SHALL see a window that says so, over the run or the lobby, and SHALL wait up to 180 s before giving the host up. The run SHALL go on where it was when the phone is back.

#### Scenario: The host is called
- **GIVEN** a run hosted on a phone
- **WHEN** it is away for 100 s
- **THEN** the friends see the window at once, nobody is thrown out, and with the host back the next thing a friend does is seen without waiting

#### Scenario: Pressing by habit
- **WHEN** the window opens while a friend is pressing the button that works, attacks or cancels
- **THEN** they do not leave the run

#### Scenario: Nobody hangs up
- **WHEN** the 180 s are over
- **THEN** a friend's player leaves the run as a dropped one does, and a host is given up with the way back in sight
