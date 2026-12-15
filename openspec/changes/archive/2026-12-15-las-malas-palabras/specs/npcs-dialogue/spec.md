## ADDED Requirements

### Requirement: Clean variants of swearing lines
Every shipped dialogue line and found text whose Spanish or English holds a swear word SHALL carry a hand-written clean variant in the same language that holds none. No other shipped text field (descriptions, tuning lines, signs) SHALL hold a swear word. A line with no clean variant shows its normal text in both settings.

#### Scenario: A swearing line ships with its clean form
- **GIVEN** the shipped content
- **WHEN** every line and found text is scanned for the word list
- **THEN** each one that swears has a clean variant that does not

#### Scenario: A description never swears
- **GIVEN** the shipped content
- **WHEN** every field with no clean variant is scanned
- **THEN** none holds a swear word
