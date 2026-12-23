## ADDED Requirements

### Requirement: What says it lies on the ground is drawn lying
The note the last run left, the note that gives the slogans' order and the clue to the padlocked box SHALL each be drawn as what their words say they are: a page under a stone, or a plank somebody scratched. Each picture SHALL be at least 12 px high and lower than the 24 px from which a picture hides what lies behind it. The plank SHALL show no number: the answer is in its words. Drawing only: where they are and what they say does not change.

#### Scenario: Solo, on the weather buoy
- **GIVEN** exactly one player, offline, on the weather buoy, the box's clue one cell from the mast
- **WHEN** the island is drawn
- **THEN** the 68 painted on the mast is whole, and the clue is a plank on the deck

#### Scenario: Solo, on the first beach
- **GIVEN** a 1-player run on the sandbar
- **WHEN** the player looks beside the hut
- **THEN** the hut's board stands on its post and the last run's note is a page under a stone

### Requirement: Words written on a thing
Where a place's words are on the thing that stands there (a boat's name, a paper on a door, a scarecrow's cardboard, a bus stop's board), the thing's picture SHALL be the sign: no board SHALL be drawn before it, and the player SHALL read it from the thing's foot, within the reach of any other sign. How a sign is drawn SHALL NOT change the island's text, its hash or its rows, so the same seed deals the same island. A sign that is a board of its own (the raft for sale, the hut's note) keeps its post.

#### Scenario: Solo, the refrigerator
- **GIVEN** exactly one player, offline, on a reef where the refrigerator ran aground
- **WHEN** the player walks up to it
- **THEN** no signpost stands before it, the prompt reads "[E] Mirar" at its foot, and it opens the words of the paper on its door

#### Scenario: The same island
- **GIVEN** a run seed
- **WHEN** the island is built before and after a picture is told that it carries the words
- **THEN** its rows and its hash are the same
