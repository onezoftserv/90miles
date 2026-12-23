## MODIFIED Requirements

### Requirement: The night leaves speech clear
The night's tint and darkness SHALL NOT darken the plate or the words of a speech bubble, whoever speaks and wherever they stand on the screen, from the first picture of the line on; the speaker and the ground round the plate and beside its tail stay as dark as before. As a line fades the dark SHALL close behind it, at least as fast as the line goes, so no lit ground is left where it was. Drawing only, on each peer's own screen. The rule holds for exactly 1 player.

#### Scenario: Solo thought at night
- **GIVEN** a 1-player night on an island, the player away from any light
- **WHEN** they say a line
- **THEN** its plate and words are drawn in their own colours and the ground beside it is dark

#### Scenario: Solo thought over dark sand
- **GIVEN** a 1-player night on an island, the player away from any light
- **WHEN** they say a line
- **THEN** no strip of lit sand shows under the plate, beside its tail

#### Scenario: Solo thought that ends
- **GIVEN** a 1-player night on an island, the player away from any light, and a line of theirs half faded
- **WHEN** the screen is drawn
- **THEN** less than half of the dark is held off where the plate is, and none once the line is gone
