## ADDED Requirements

### Requirement: Spoken lines are legible
A speech bubble SHALL show its words in the HUD's font, cream on a dark plate with a cream edge, as wide as its words up to 160 px and wrapped past that. It SHALL stay the longer of the time it was given and 1.5 s plus 0.07 s for each glyph. When an interact prompt lies where the bubble would be drawn, the bubble sits above the prompt.

#### Scenario: One player says a long line
- **GIVEN** one player offline
- **WHEN** a line of 46 glyphs is shown over them
- **THEN** it wraps to more than one row on its plate
- **AND** it stays longer than a quick-chat phrase's 2.5 s

#### Scenario: A short phrase
- **GIVEN** the phrase "¡Dale!"
- **WHEN** it is shown
- **THEN** it stays 2.5 s
