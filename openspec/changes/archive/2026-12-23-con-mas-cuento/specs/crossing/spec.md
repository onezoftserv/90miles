## ADDED Requirements

### Requirement: What a crossing says every time, in other words
The cutter that closes the coast SHALL have at least 27 hails for its sweep. These lines of a crossing SHALL have at least three ways each, in Spanish and in English: the cutter's warning, the Gulf Stream's line, a squall still far, the paddle, the watch at the bow, the hand line and the ropes named to free hands, a rock that hit, the course taken up again, and a swell being held through, held and lost; those a run shows several times (a rock that hit, the Gulf Stream's line, the watch at the bow, a swell held through and held) SHALL have at least six. The Straits' opening SHALL have at least three ways of its pages, and as many as they read when the fisherman is coming; both pages shown are of one way. The texts other requirements quote for these are the first ways.

Each player's own game SHALL show the first way they have not read, in this run or an earlier one of their profile, the first way before the others, and once all were read the one read longest ago. A way stays the same while it shows. When the same thing happens again on one crossing (another rock, another swell, the course lost and taken up again), it SHALL be told in the next way and not in the words of the time before.

Every way SHALL give the same instruction as the first where the first gives one, and fit the row's two lines. What is ahead and from which side it comes keeps one wording. Words only: nothing is sent and the crossing does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three crossings
- **GIVEN** exactly one player, offline, on a new profile
- **WHEN** three crossings open with the cutter's warning
- **THEN** the first is warned as always, and the second and the third in two other ways, each of which says to lie down or make for the dark side

#### Scenario: Solo, the second rock
- **GIVEN** exactly one player, offline, on whose raft a rock has just hit
- **WHEN** a second rock hits on the same crossing
- **THEN** the row says it in other words than the first time

#### Scenario: Solo, the last stretch
- **GIVEN** exactly one player, offline, on their second run to the Straits
- **WHEN** the crossing opens
- **THEN** its two pages are the two pages of one way they have not read
