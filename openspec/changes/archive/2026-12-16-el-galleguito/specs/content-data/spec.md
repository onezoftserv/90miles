## ADDED Requirements

### Requirement: Perch lines on a creature
A creature SHALL carry its perch ride lines as data: a rider line, a seen line, a theft line and a dropping line, each a handwritten line with Spanish, English and an optional clean variant, and the seconds its rider carries it before the dropping line. A line left empty is never said. The content check SHALL report, naming the creature:
- perch lines on a creature that does not ride perched;
- a perch line missing its Spanish or its English text;
- a dropping line with no time, or a dropping time with no line.

The shipped galleguito carries all four, and a solo player hears the three that are theirs.

#### Scenario: Lines on a crab
- **GIVEN** a land creature with a rider line
- **WHEN** the content is checked
- **THEN** one problem names the creature and its lines

#### Scenario: A line in one language
- **GIVEN** a perch rider whose theft line has Spanish text and no English
- **WHEN** the content is checked
- **THEN** one problem names the creature and the theft line

#### Scenario: The shipped gull passes
- **GIVEN** the shipped content
- **WHEN** it is checked
- **THEN** no problem names the galleguito, and its four lines and a 40 s dropping time are there
