## ADDED Requirements

### Requirement: Windows as tall as what they say
The windows that people and things open beside the player (a trade, a talk's answers, a find, the raft's locker, the domino lock) SHALL be as tall as the rows they show: their head over a thin rule, their rows, the highlighted one on a blue bar, and the keys apart at the foot. Those at the left edge SHALL end where the crafting list ends (y 302, or 290 with large letters) and grow upwards, never past the crafting list's own room. Every row of every shipped window SHALL fit whole in Spanish and English at both sizes of letters. With exactly 1 player, offline, the same.

#### Scenario: Solo, a short window
- **GIVEN** one offline player at a trader with two offers
- **WHEN** the trade opens
- **THEN** its window ends at y 302 and is only as tall as its head, its rows and its keys

#### Scenario: Solo, large letters
- **GIVEN** one offline player with "Grande" letters
- **WHEN** any shipped find opens
- **THEN** each of its rows is whole inside the window
