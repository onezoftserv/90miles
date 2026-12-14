## ADDED Requirements

### Requirement: Rodríguez's favour in the ending
When the run is marked by Rodríguez's favour (`captura_trato`), each of the five ending cards SHALL show one more line after its other epilogue lines and before its credits: in every landing ending, that night Rodríguez draws a little star in the margin of Caridad's old book; in *Devuelto*, no handwriting helps on the boat that takes the party back. Ending selection does not change, and a run without the favour shows neither line. Every peer shows the same card, and the same holds with 1 player.

#### Scenario: Solo landing after the favour
- **GIVEN** a 1-player run that used Rodríguez's favour and lands
- **WHEN** `solo` plays
- **THEN** its card shows the star line after the piling line and before the credits

#### Scenario: Returned after the favour
- **GIVEN** a 1-player run that used the favour and ends in `devuelto`
- **WHEN** the card shows
- **THEN** it shows the *Devuelto* line, not the star line, before the credits

#### Scenario: No favour, no line
- **GIVEN** a run that never used the favour
- **WHEN** any of the five cards shows
- **THEN** neither line is on it
