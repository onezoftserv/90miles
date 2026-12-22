## ADDED Requirements

### Requirement: Speech bubbles keep clear of the HUD's windows
A speech bubble whose plate would lie under a HUD window or past the picture's side SHALL move sideways by the least that clears both, its tail still over the speaker and at least 6 px from the plate's side. When no such place is that near, the plate SHALL hang under the speaker by the same rule, tail up, and stay there while there is room; with none there either it stays centred over the speaker. Each peer does this for its own screen. The rule holds for exactly 1 player.

#### Scenario: Solo line beside the meters
- **GIVEN** a 1-player run, the player standing still 30 px right of the meters' window at its height
- **WHEN** they say a line whose plate is 166 px wide
- **THEN** the plate touches no HUD window and its tail is over the player

#### Scenario: Solo line with room
- **GIVEN** a 1-player run, the player in the middle of the picture
- **WHEN** they say a line
- **THEN** the plate is centred over them

#### Scenario: Solo line at sea
- **GIVEN** a 1-player run, the player on the raft with the crossing's bar right over them
- **WHEN** they say a line that would lie behind the bar
- **THEN** the plate hangs under them and stays there when the bar goes
