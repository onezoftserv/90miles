# Spec Delta

## ADDED Requirements

### Requirement: A generator's sounds
A generator's data SHALL name its hum (a loop) and its cough (a one-shot) by sound id, each empty for silence; the content check SHALL report a named sound the sound bank does not hold.

#### Scenario: A sound not in the bank
- **GIVEN** the resort's generator with its hum renamed to an id the bank does not hold
- **WHEN** the content check reads it
- **THEN** it reports that sound
