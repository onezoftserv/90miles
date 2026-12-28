## ADDED Requirements

### Requirement: You are seen through a friend's words
A speech bubble of another player that lies over the drawn body of the player whose screen it is SHALL be drawn as see-through as one over what hunts, going there and back in the same steps, and stay readable. In the dark it therefore stays as strong as the night is, so that no window of daylight opens round the words, and the figure shows only faintly. The player's own bubble, and what the people of the island say, do not change by it, nor does any bubble's place. With exactly 1 player, offline, no other player speaks and no bubble thins out by this.

#### Scenario: A friend is hungry while you work
- **GIVEN** two players by day, one three tiles below the other, who builds the raft
- **WHEN** the one below says a line of three rows and it lies over the builder
- **THEN** on the builder's screen the figure is seen through the plate within 0.15 s and the words are read; on the speaker's own screen the plate is whole

#### Scenario: Solo, one's own words
- **GIVEN** a solo player, offline
- **WHEN** they say something and the bubble hangs over or under them
- **THEN** its plate is whole
