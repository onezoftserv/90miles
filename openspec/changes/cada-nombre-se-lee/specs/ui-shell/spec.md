## ADDED Requirements

### Requirement: A crab's name gives way
The name over a dead teammate's crab SHALL lie on no other name and on no health strip: beside a named friend, or behind another crab, it SHALL go up a row at a time until it is clear, and SHALL go back to its place once they part. While somebody else's words, the prompt or a window of the HUD lie on it, it SHALL NOT be drawn. What the crab itself says stands over it. A solo player has no crab.

#### Scenario: Beside a hurt friend
- **GIVEN** three players, one dead and going about as a crab and one with 60 health
- **WHEN** the crab stops at the hurt one's feet
- **THEN** both names are read whole, the crab's over the other's

#### Scenario: Two crabs together
- **GIVEN** two dead teammates whose crabs stand 5 px apart
- **WHEN** a living one looks at them
- **THEN** the nearer crab's name keeps its place and the other's is a row above it

#### Scenario: Under what somebody says
- **GIVEN** a crab behind a friend who is talking, its name under their words
- **WHEN** the picture is drawn
- **THEN** the words are read whole with no piece of a name beside them, and the name is back when they go
