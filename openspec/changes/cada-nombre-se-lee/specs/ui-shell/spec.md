## ADDED Requirements

### Requirement: A crab's name gives way
The name over a dead teammate's crab SHALL lie on no other name and on no health strip: beside a named friend, or behind another crab, it SHALL go up a row at a time until it is clear, and SHALL go back to its place once they part. While somebody else's words, the prompt or a window of the HUD lie on it, it SHALL NOT be drawn. What the crab itself says stands over it, and so does the chevron over a fallen friend. A solo player has no crab.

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

#### Scenario: Both called to the same friend
- **GIVEN** two dead teammates who watch the same friend, who stands still
- **WHEN** both press the crab's key
- **THEN** the two crabs come up on one point, and the name of the one drawn behind is a row over the other's

#### Scenario: The list open
- **GIVEN** a crab, or a hurt friend, whose name the open crafting list or a sign's paper would cut in two
- **WHEN** the picture is drawn
- **THEN** no half of the name is seen beside it

#### Scenario: A friend falls beside the crab
- **GIVEN** a crab at the feet of a friend who goes down, its name a row over theirs
- **WHEN** the red chevron shows
- **THEN** it stands over both names

### Requirement: The edge of the picture and a crab's name
At a side of the picture the name over a crab SHALL move aside, as a friend's does, so that all of it is read, and a crab that goes out of the picture SHALL take its name along. A row of letters that the top or the foot of the picture would cut SHALL NOT be drawn.

#### Scenario: The crab at the side
- **GIVEN** a crab 6 px from the left side of the picture
- **WHEN** the picture is drawn
- **THEN** its whole name stands inside, and goes back over the crab as it walks in
