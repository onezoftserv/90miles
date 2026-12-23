## ADDED Requirements

### Requirement: No wait without a word
On a phone and on a computer, a run asked for from the title, or again from the summary, SHALL first cover the picture with a line and then load. While it covers, nothing pressed (a finger, the back gesture, a key, a button) SHALL do anything. It SHALL go once the run is drawn, and presses SHALL count from that moment. With no window a new run SHALL load in the same call, with nothing shown.

#### Scenario: A new run
- **WHEN** a player alone on a phone chooses an oficio
- **THEN** a line covers the picture, and the run is there when it goes

#### Scenario: Going on with a run
- **WHEN** a player alone on a phone goes on with a run whose island is made already
- **THEN** a line still covers the picture until the run is there

#### Scenario: A computer
- **WHEN** a player alone on a computer asks for a new run
- **THEN** the same line covers the picture until the run is there

### Requirement: The night does not stop the picture the first time
On a phone, the shaders that a run needs after its first picture (the night, the fog, the heat) SHALL be drawn once under the first line.

#### Scenario: The first night
- **WHEN** a player alone on a phone sees their first night
- **THEN** its shader was compiled already
