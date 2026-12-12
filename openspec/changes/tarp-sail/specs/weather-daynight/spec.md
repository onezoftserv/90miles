# Spec Delta

## ADDED Requirements

### Requirement: Trade wind after the squall
The trade wind (`brisa`) SHALL be a `WeatherData` state that is never picked by the phase roll: every squall SHALL be followed by it for 180 s, and it by calm. In the trade wind sails work, heat rises at ×1 and the sky is clear. The same holds with exactly 1 player.

#### Scenario: The wind the squall leaves
- **GIVEN** a squall running
- **WHEN** it ends
- **THEN** the weather is the trade wind, and 180 s later calm

#### Scenario: Never rolled
- **GIVEN** the shipped weather
- **WHEN** a phase begins in calm weather
- **THEN** the trade wind is never the roll

## MODIFIED Requirements

### Requirement: Weather states
The manager SHALL hold one of: calm (scorching), trade-wind, squall, fog, hurricane. Transitions other than the squall are rolled per phase with chain-based weights; the squall comes from the squall pressure (see "Squall pressure"); a squall is announced 60 s early by a dark horizon line; a hurricane is announced one day early by an NPC.

Until chains exist calm is the only weather in the phase roll. When a phase begins and the weather is calm with nothing warned, the host picks the next weather among the `WeatherData` states whose trigger is the phase roll and that are allowed in that phase, by their roll weight; a state whose trigger is the pressure is never picked. A squall, however it began, is warned at once (`weather_warned`, the horizon line shows), starts 60 s later, lasts 2 real minutes and is followed by the trade wind for 180 s and then calm (tarp-sail); no roll happens while a squall is warned or running. `weather_changed` is emitted on every change; what a squall does to fires, rafts, patrols and morale belongs to the capabilities that listen for it. Weather works the same with exactly 1 player.

#### Scenario: Squall warning
- **GIVEN** the squall pressure breaks
- **WHEN** it is 60 s before the squall starts
- **THEN** a dark horizon line appears

#### Scenario: Squall runs its course
- **GIVEN** a squall warned
- **WHEN** 60 s pass, and then 120 s more
- **THEN** the weather turns to squall after the 60 s and to the trade wind after the 120 s, `weather_changed` firing each time, and the horizon line is gone once the squall starts

#### Scenario: No roll during a squall
- **GIVEN** a squall that is warned or running
- **WHEN** a new phase begins
- **THEN** no weather is rolled and no second squall is warned

#### Scenario: The squall is not in the phase roll
- **GIVEN** the shipped calm and squall
- **WHEN** 40 phases begin in calm weather with the pressure standing still
- **THEN** no squall is warned

### Requirement: Calm and squall data
Calm and squall SHALL be `WeatherData` files in `game/resources/weather/` that pass the content validator. Every number of the clock's presentation, the roll and the squall pressure SHALL be read from data (`day_cycle.tres`, the weather files, `squall_pressure.tres`), so retuning never needs a script edit. Calm is scorching (heat ×2, clear sky); squall is a storm triggered by the pressure, warned 60 s early by the horizon line, lasting 120 s, followed by the trade wind (`brisa`, tarp-sail), which lasts 180 s and is followed by calm. The squall keeps a roll weight, which only the crossing reads for its own squall. The pressure's numbers and tint colours are provisional until a playtest (`docs/GAME_DESIGN.md` §5). The same data applies with exactly 1 player.

#### Scenario: Weather files validate
- **GIVEN** the content catalog
- **WHEN** the content validator runs
- **THEN** calm and squall load as `WeatherData` with no errors, squall triggered by the pressure, lasting 120 s with a 60 s horizon-line warning followed by the trade wind, and calm with a heat factor of 2

#### Scenario: The pressure data makes a squall certain
- **GIVEN** `squall_pressure.tres`
- **WHEN** it is read
- **THEN** it names the squall, its grace, rest, goals and forecast lead are above 0, and it lists a rise above 0 for every island that never falls from one island to the next
