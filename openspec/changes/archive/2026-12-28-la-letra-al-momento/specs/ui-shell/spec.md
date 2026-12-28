## ADDED Requirements

### Requirement: What is on show takes the new letters
When the size of the letters changes during a run, the line of news and the found note on show SHALL be written at once in the new size and stand where they would have stood in it, for the time they had left. It is the same with exactly 1 player, offline.

#### Scenario: Solo, back to small letters under a line of two rows
- **GIVEN** a solo player, offline, with large letters and a line of news of two rows on show
- **WHEN** they pick "Letra: Normal" and go back to the run
- **THEN** the line is in small letters, clear of the selected item's line
- **AND** it goes when its time is up, not later
