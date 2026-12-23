## ADDED Requirements

### Requirement: No prompt for who rests
The HUD SHALL show no interact prompt while the local player rests (a siesta, the night, a bed, the wait in the shade) or sits at the dominoes table: any key gets them up, E among them, so E does nothing else. The prompt is back as soon as they are on their feet. Each peer decides this for its own player, and solo is the same.

#### Scenario: Solo, at the dominoes table
- **GIVEN** a solo player at the dominoes table with a companion, within 1 tile of the box
- **WHEN** the HUD is drawn
- **THEN** no prompt shows, and it shows again once they are on their feet
