# Spec Delta

## MODIFIED Requirements

### Requirement: Weather states
The manager SHALL hold one of: calm (scorching), trade-wind, squall, fog, hurricane. Transitions other than the squall are rolled per phase with chain-based weights; the squall comes from the squall pressure (see "Squall pressure"); a squall is announced 60 s early by a dark horizon line; a hurricane is announced one day early by an NPC.

Until chains exist calm is the only weather in the phase roll. When a phase begins and the weather is calm with nothing warned, the host picks the next weather among the `WeatherData` states whose trigger is the phase roll and that are allowed in that phase, by their roll weight; a state whose trigger is the pressure is never picked. A squall, however it began, is warned at once (`weather_warned`, the horizon line shows), starts 60 s later, lasts 2 real minutes and is followed by calm; no roll happens while a squall is warned or running. `weather_changed` is emitted on every change; what a squall does to fires, rafts, patrols and morale belongs to the capabilities that listen for it. Weather works the same with exactly 1 player.

#### Scenario: Squall warning
- **GIVEN** the squall pressure breaks
- **WHEN** it is 60 s before the squall starts
- **THEN** a dark horizon line appears

#### Scenario: Squall runs its course
- **GIVEN** a squall warned
- **WHEN** 60 s pass, and then 120 s more
- **THEN** the weather turns to squall after the 60 s and back to calm after the 120 s, `weather_changed` firing each time, and the horizon line is gone once the squall starts

#### Scenario: No roll during a squall
- **GIVEN** a squall that is warned or running
- **WHEN** a new phase begins
- **THEN** no weather is rolled and no second squall is warned

#### Scenario: The squall is not in the phase roll
- **GIVEN** the shipped calm and squall
- **WHEN** 40 phases begin in calm weather with the pressure standing still
- **THEN** no squall is warned

### Requirement: Weather sync
Weather state and phase SHALL be host-authoritative and synced to clients on change and on join.

The host sends the time of day, day, weather, the squall warning, the time left on the current weather and whether a squall is forecast to every client when it joins, whenever the phase or weather changes, a squall is warned or a forecast begins, and every 10 s in between. A client's clock runs between messages but never rolls weather and never builds pressure; it takes the host's values when they arrive, and ignores clock messages not sent by the host and values out of range. A state with no forecast value reads as no forecast. The pressure itself is never sent. With exactly 1 player (solo, offline) nothing is sent and the host's clock is the only one.

#### Scenario: Join during fog
- GIVEN the host's weather is fog and the phase is night
- WHEN a client joins
- THEN the client receives fog and night from the host

#### Scenario: Client follows a squall
- **GIVEN** a client connected to a host in calm weather
- **WHEN** the host's pressure nears its goal, breaks, and the squall starts
- **THEN** the client's forecast shows first with no horizon line, then its horizon line, then its weather is squall and the forecast is over, and the client's own pressure never left zero

#### Scenario: Joining into a forecast
- **GIVEN** a host whose squall is forecast
- **WHEN** a client joins
- **THEN** the client's forecast shows

#### Scenario: Forged clock ignored
- **GIVEN** two clients connected to a host
- **WHEN** one client sends the other a clock message
- **THEN** the other client's time and weather do not change

### Requirement: Calm and squall data
Calm and squall SHALL be `WeatherData` files in `game/resources/weather/` that pass the content validator. Every number of the clock's presentation, the roll and the squall pressure SHALL be read from data (`day_cycle.tres`, the weather files, `squall_pressure.tres`), so retuning never needs a script edit. Calm is scorching (heat ×2, clear sky); squall is a storm triggered by the pressure, warned 60 s early by the horizon line, lasting 120 s, followed by calm. The squall keeps a roll weight, which only the crossing reads for its own squall. The pressure's numbers and tint colours are provisional until a playtest (`docs/GAME_DESIGN.md` §5). The same data applies with exactly 1 player.

#### Scenario: Weather files validate
- **GIVEN** the content catalog
- **WHEN** the content validator runs
- **THEN** calm and squall load as `WeatherData` with no errors, squall triggered by the pressure, lasting 120 s with a 60 s horizon-line warning followed by calm, and calm with a heat factor of 2

#### Scenario: The pressure data makes a squall certain
- **GIVEN** `squall_pressure.tres`
- **WHEN** it is read
- **THEN** it names the squall, its grace, rest, goals and forecast lead are above 0, and it lists a rise above 0 for every island that never falls from one island to the next

## ADDED Requirements

### Requirement: Squall pressure
The host SHALL keep a hidden squall pressure for the run. It starts at 0 when a run starts and does not rise for the data's grace time (240 s). After that it rises every second in which no weather is warned and no squall is falling, by the data's rise for the number of islands reached (0.14 a second on the first island up to 0.24 on the sixth and after). When it reaches its goal, a value between the data's two bounds (80 and 120) picked from the run seed and the squall's number, the squall is warned exactly as a rolled weather would be. When a squall starts, whatever began it, the pressure returns to 0 and does not rise for the data's rest time (180 s) of open sky after the squall. So a run always gets a squall, never one at its start and never two in a row, and two runs with the same seed and the same journey get their squalls at the same times. A new run resets it. While weather rolls are off (`rolls_enabled` false: a client, or a test that freezes the weather) the pressure does not move. With exactly 1 player, offline, the pressure runs the same on the one sky; no rule here needs a teammate.

#### Scenario: Solo always gets a squall, never at the start
- **GIVEN** one offline player starting a run on the first island, for each of several run seeds
- **WHEN** the sky runs for the grace time plus the time the largest goal takes plus the warning
- **THEN** exactly one squall has started, and it was not warned before the grace time plus the time the smallest goal takes

#### Scenario: Never two in a row
- **GIVEN** a run on its last island, where pressure rises fastest
- **WHEN** 100 minutes pass
- **THEN** several squalls have come, and each was warned no sooner after the last one ended than the rest time plus the time the smallest goal takes

#### Scenario: A squall from elsewhere rests the pressure
- **GIVEN** a pressure near its goal
- **WHEN** a squall is started by something else
- **THEN** the pressure is 0, and nothing is warned during that squall or the rest time after it

#### Scenario: Same seed, same squalls
- **GIVEN** two runs with the same seed and a third with another
- **WHEN** each sky runs for the same time in the same steps
- **THEN** the first two warn their squalls at the same seconds and the third at others

#### Scenario: Later islands sooner
- **GIVEN** the same seed with 1 island reached and with 6
- **WHEN** each sky runs from the start
- **THEN** the first squall is warned earlier with 6

#### Scenario: Frozen weather
- **GIVEN** a sky with weather rolls off
- **WHEN** over an hour passes
- **THEN** the pressure is still 0, nothing was forecast or warned and the weather is calm

### Requirement: Squall forecast
A squall SHALL be forecast before its horizon line. When the pressure is within the data's forecast lead (90 s) of breaking at its current pace, the sky's forecast flag goes up and `weather_forecast` is emitted once; the flag stays up through the warning and goes down when the squall starts. On every peer, when the flag goes up, that peer's own player, if standing, says one of the data's handwritten lines (4 to 6, Spanish with English beside, in Cuban voice) in a bubble only that peer sees, in the session's language and never the same line twice running; a peer whose player cannot speak (downed, in a last stand, dead) reads the short hint on the notice row instead. A quiet rumble plays once. While the flag is up and the weather is clear, the HUD's weather window reads the hint ("Viene agua" / "Rain coming"); once the squall falls it reads the squall's name. Nothing is said while a screen covers the run. The forecast is drawing and sound only: it changes no meter and nothing in the simulation. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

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
