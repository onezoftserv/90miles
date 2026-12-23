## MODIFIED Requirements

### Requirement: Squall forecast
A squall SHALL be forecast before its horizon line. When the pressure is within the data's forecast lead (90 s) of breaking at its current pace, the sky's forecast flag goes up and `weather_forecast` is emitted once; the flag stays up through the warning and goes down when the squall starts. On every peer, when the flag goes up, that peer's own player, if standing, says one of the data's handwritten lines (4 to 9, Spanish with English beside, in Cuban voice) in a bubble only that peer sees, in the session's language and never the same line twice running; a peer whose player cannot speak (downed, in a last stand, dead) reads the short hint on the notice row instead. A quiet rumble plays once. While the flag is up and the weather is clear, the HUD's weather window reads the hint ("Viene agua" / "Rain coming"); once the squall falls it reads the squall's name. Nothing is said while a screen covers the run. The forecast is drawing and sound only: it changes no meter and nothing in the simulation. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

#### Scenario: Solo feels it coming
- **GIVEN** one offline player in open sky, with no bubble and no weather window
- **WHEN** the pressure comes within 90 s of breaking
- **THEN** the player says one of the lines, the rumble plays once, the weather window reads "Viene agua", there is no horizon line yet and no meter changed; 90 s later the horizon line shows

#### Scenario: The hint ends with the rain
- **GIVEN** a forecast
- **WHEN** the squall starts
- **THEN** the forecast is over and the weather window reads "Turbonada"

#### Scenario: English
- **GIVEN** a session in English
- **WHEN** the forecast begins
- **THEN** the player says the English line

#### Scenario: A downed player
- **GIVEN** one offline player who is downed
- **WHEN** the forecast begins
- **THEN** no bubble shows, the rumble still plays and the hint still reads

#### Scenario: Not the same line twice
- **GIVEN** four forecasts in one run
- **WHEN** the same player speaks at each
- **THEN** no line follows itself
