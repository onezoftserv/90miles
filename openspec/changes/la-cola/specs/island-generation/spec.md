## ADDED Requirements

### Requirement: A choice that takes time
A set piece's choice with `after_s` SHALL, when taken, start a wait instead of closing the piece: its line is read by everyone, and it is due `after_s` seconds later on the run's clock, so whatever makes the clock faster shortens it. Meanwhile the piece SHALL stay open with its other choices, and one of them taken SHALL call the wait off. The prompt SHALL show the seconds left, then that it is due.

#### Scenario: A lone player loses patience
- **GIVEN** one offline player waiting
- **WHEN** they take another of the piece's choices
- **THEN** that one closes the piece and the wait never pays

### Requirement: A turn that is kept
Once a wait is due, the host SHALL give it to the nearest player who can act, holds its needs and stands within the site's reach, as if they had just picked it; with nobody there every player SHALL be told once and it SHALL keep.

#### Scenario: A lone player waits elsewhere
- **GIVEN** one offline player who picked a choice of 150 s and walked off
- **WHEN** 151 s of the clock pass and they come back
- **THEN** they were told it was due, and it is theirs on arrival

### Requirement: The queue at the well
The coast cay's village SHALL stand set piece `la_cola` on 40% of its runs, once a run, by its own dice: three balseros in line at the rusted well, whose drinking spot is shut while the piece is open. Its choices: wait 150 s for 2 well cups; cut in for 2 cups now at 15 Salud for the picker (refused below 25) and 10 Ánimo for each player within 8 tiles; or, with a Maestro within 5 tiles, 3 cups now and 10 Ánimo for every player. Any of them SHALL send the queue off and open the well.

#### Scenario: A lone player who is no Maestro
- **GIVEN** one offline Pescador at the queue
- **WHEN** they open the panel
- **THEN** they may wait or cut in, and organizing it is refused with its line

#### Scenario: A lone Maestro
- **GIVEN** one offline Maestro
- **WHEN** they organize it
- **THEN** 3 cups lie at the well and they gain 10 Ánimo
