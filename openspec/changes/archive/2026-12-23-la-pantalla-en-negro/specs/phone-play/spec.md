## ADDED Requirements

### Requirement: The picture comes back with the player
When a phone comes back to the game and nothing has been drawn for two seconds, the game SHALL have Android make its surface again, without the player doing anything and with the run as it was. A phone that draws SHALL NOT be touched, nor one that is out of sight. On a computer nothing SHALL be asked.

#### Scenario: Black after coming back, alone
- **GIVEN** exactly 1 player in a run on a phone, with no network
- **WHEN** the phone leaves and comes back during one long picture and the engine stops drawing
- **THEN** the picture is back within three seconds and the run goes on

#### Scenario: A phone that is well
- **WHEN** the player leaves for a moment and comes back and the game draws
- **THEN** its surface is left alone
