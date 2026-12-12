# Spec Delta

## ADDED Requirements

### Requirement: The line row shows a long line whole
The crossing HUD's line row SHALL show a line longer than its 40 glyphs whole, broken at its spaces into at most two rows, the row growing to two rows' height (under the drift gauge when one shows) and back to one row for a short line. Every line the row can show (the crossing text, the cutter's lines, the Strait's opening pages, the swell's, the stern line's, the overboard item's, the bottle's and the stove's sea lines, in both languages) SHALL fit two rows. The Strait's opening SHALL show page by page, the pages sharing its time in turn.

#### Scenario: Solo, the cutter warns as the crossing starts
- **GIVEN** a 1-player crossing that closes act 1, offline
- **WHEN** the cutter's warning shows
- **THEN** the whole line shows in two rows and nothing is cut from its ends

#### Scenario: Solo, the Strait's opening
- **GIVEN** a 1-player final crossing, offline
- **WHEN** it starts
- **THEN** the opening's first page shows in two rows, its second page halfway through the opening's time, and then the row is free

#### Scenario: A short line
- **GIVEN** a squall's first call on any crossing
- **WHEN** it shows
- **THEN** the row stays one row tall
