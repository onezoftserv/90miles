## ADDED Requirements

### Requirement: A found page's chance
A found page with a chance below 1 SHALL be laid on an island it is due on only when that island's roll comes up: one roll of the run seed, the page's item, its point of interest and the island's place in the run, so the same island rolls the same on every load and no other dice move. An island whose roll fails does not count toward the page's islands. Chance 1 always lays it. Solo and co-op are the same.

#### Scenario: The same island rolls the same
- **GIVEN** one offline player and a page with chance 0.4 whose roll comes up on island 3
- **WHEN** island 3 loads again after a capture
- **THEN** the page lies there again

#### Scenario: Forty in a hundred
- **WHEN** a 0.4 page's roll is taken for run seeds 1 to 1000 on one island
- **THEN** it comes up on 350 to 450 of them
