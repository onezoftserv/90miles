## MODIFIED Requirements

### Requirement: Act name on arrival
When the party arrives on an island whose act (`Journey.act`) differs from the act of the island it left, the journey row SHALL show the act's name (`Journey.act_name`: "El arrecife"; "The reef") in the sun yellow in place of the miles for 4 seconds of the time the row is on show, then the miles again; a paper card covering the row, and the shell's fade while it covers the picture, hold the name back until they leave. The run's first island announces nothing. The name never blinks or fades. With exactly 1 player, offline, it shows the same.

#### Scenario: Into the reef
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 from island 2
- **WHEN** the HUD is drawn
- **THEN** the row reads "El arrecife" in the sun yellow for 4 seconds and then "Milla 20 de 90" in cream

#### Scenario: The same act
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 2 from island 1, or on island 4 from island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads the miles at once and names no act

#### Scenario: A covering card first
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 while a paper card covers the journey row for 6 seconds
- **WHEN** the card leaves
- **THEN** the row shows "El arrecife" for 4 seconds from then

#### Scenario: The dark of the landing first
- **GIVEN** a solo player, offline, with exactly 1 player, who arrives on island 3 under the fade of the landing
- **WHEN** the fade no longer covers the picture
- **THEN** the row shows "El arrecife" for 4 seconds from then
