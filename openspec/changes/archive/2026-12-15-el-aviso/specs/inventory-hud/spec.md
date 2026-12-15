## ADDED Requirements

### Requirement: A refusal line pops in and fades out
A refusal line in the notice row SHALL rise into the row from a couple of pixels lower in whole-pixel steps within about a tenth of a second, and SHALL fade out over its last 0.3 s instead of vanishing. The resting line SHALL neither rise nor fade. The text and how long it shows SHALL not change.

#### Scenario: Solo, nothing to use
- **WHEN** one player offline presses use with nothing in hand
- **THEN** "No tienes nada ahí." rises into its row, holds, and fades out by the end of its 2 s
