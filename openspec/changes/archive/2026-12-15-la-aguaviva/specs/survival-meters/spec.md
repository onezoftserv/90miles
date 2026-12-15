## ADDED Requirements

### Requirement: Stung
The STUNG status SHALL last `stung_s` after the latest sting, drain thirst `stung_thirst_factor` times as fast while it lasts, and show "Picao" on the meters panel.

#### Scenario: A sting
- **WHEN** a player is stung
- **THEN** "Picao" shows, thirst drains 1.5 times as fast, and both end 30 s later

#### Scenario: Solo
- **WHEN** one player offline is stung
- **THEN** the same happens
