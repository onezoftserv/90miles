## ADDED Requirements

### Requirement: Every cause of death has English
With English chosen, the label of every fixed cause of death SHALL show in English, the hurricane's and the lightning's included.

#### Scenario: Solo, killed by the hurricane
- **GIVEN** a solo run in English
- **WHEN** the hurricane kills the player
- **THEN** the summary names "the hurricane"

### Requirement: The clock's moon reads as a moon
The clock row's moon mark SHALL be a full disc with darker craters, not a crescent, because at 5x5 pixels a crescent beside the hours reads as the letter C. Drawing only; the same with exactly 1 player.

#### Scenario: A solo morning's clock
- **GIVEN** a solo run at 09:00
- **WHEN** the clock row is drawn
- **THEN** a disc stands before the "11h" left until dark
