## MODIFIED Requirements

### Requirement: First sights take turns
A kind's first-sight line SHALL be up for its whole time (1.5 s plus 1 s per 15 characters) before another kind's is said. With several new kinds in sight, those that can hurt (damage of their own, or the coast guard) go first, then the nearest. Only a kind that can hurt cuts in on a harmless one's line, no sooner than 1 s after it began, and the harmless line is said again afterwards. A harmless kind's line waits while the player says something else or somebody is talking to them, and none is said while the shell's fade covers this peer's picture. A kind whose turn has not come SHALL NOT be kept as seen. Solo: the same.

#### Scenario: Two harmless kinds
- **GIVEN** 1 player with a hutía 2 tiles away and a pelican 4 tiles away, both never seen
- **WHEN** they come into sight together
- **THEN** the hutía's line is up for its whole time and the pelican's follows it

#### Scenario: A warning cuts in
- **GIVEN** 1 player saying the hutía's line
- **WHEN** a land crab never seen before comes into sight
- **THEN** the crab's line takes its place, has its whole time, and the hutía's is said again

#### Scenario: Under the dark screen
- **GIVEN** 1 player whose picture is covered by the fade of a landing, with a land crab in sight
- **WHEN** two seconds go by
- **THEN** nothing is said and the crab is not kept as seen, and its line is said once the picture is back

#### Scenario: In a talk
- **GIVEN** 1 player with a talk open and a pelican never seen in sight
- **WHEN** a land crab never seen comes close, and later the talk is closed
- **THEN** the crab's line is said at once, over the talk, and the pelican's once the talk is closed
