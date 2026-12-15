## ADDED Requirements

### Requirement: A loop holds nothing cached at quit
A loop SHALL play a copy of its bank stream that has no resource path, made once per loop id and reused, so a loop still stopping as the game quits leaves no cached resource in use.

#### Scenario: The title music at quit
- **GIVEN** the title screen with its music playing, solo and offline
- **WHEN** the game quits
- **THEN** the loop's player held a pathless copy of the music, and no cached resource is reported in use at exit
