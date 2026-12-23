## ADDED Requirements

### Requirement: The player finishes what they are saying
A line that the weather, a squall felt coming, the tide, the red tide, the norte, the hurricane, the wind on something worn, smoke or a rag seen far off or a landing makes the local player say SHALL wait while there is a line over their head that has not had its reading time (1.5 s and 0.07 s a glyph), and be said after it, in the order they came. A line that cannot wait (a danger, a wound, an answer, a chat phrase, the water entering the cave they are in) SHALL be said at once (a wound waits only for a line that could not wait either, and for a friend beside them who is speaking); one of the first kind that it cuts before it was up for six tenths of its reading time, all its times together, SHALL be said again after it. A line that has waited 15 s, or whose speaker can no longer speak, SHALL be dropped. When a player is taken to sea or set down on a beach, what is over their head and what waits behind it SHALL go, on every screen. This holds the same with exactly 1 player, offline.

#### Scenario: Rain while the sun's line is up
- **GIVEN** one offline player who has just said what cures a sunstroke
- **WHEN** fog comes in
- **THEN** the sunstroke's line stays its whole reading time, and then the player says the fog's

#### Scenario: A danger cuts in
- **GIVEN** a player half a second into a line about the sky
- **WHEN** they see a shark
- **THEN** the shark's line shows at once, and the sky's is said again after it

#### Scenario: Old news
- **GIVEN** a line that has waited 15 s behind others
- **WHEN** its turn would come
- **THEN** it is not said

#### Scenario: Said at sea
- **GIVEN** one offline player in the water at the end of a crossing, saying that swimming tires and there is nowhere to catch one's breath
- **WHEN** they land on the next island
- **THEN** nothing is over their head until they say something of the new beach

#### Scenario: A wound cuts in
- **GIVEN** one offline player who has just begun to say what the sky is up to
- **WHEN** something bites them and they bleed
- **THEN** what cures it is said at once, and the sky's line after it
