# Spec Delta

## ADDED Requirements

### Requirement: Phase rolls repeat with the run seed
Once a run has started, each phase roll on the host SHALL draw from dice of its own, seeded by the SHA-256 of the run seed, the day, the phase and the islands reached, so two runs with the same seed and the same journey get the same weather at the same times and no other system's draws move it. A weather cycle that was never given a run seed draws from its own generator. Clients never roll. With exactly 1 player, offline, the one player's run rolls the same way; no rule here needs a teammate.

#### Scenario: Same seed, same mornings
- **GIVEN** two runs with the same seed on the same reef
- **WHEN** the day phase begins on each of their first ten days
- **THEN** each morning brings the same weather in both runs

#### Scenario: The roll's own dice
- **GIVEN** a run seed, a day, the day phase and an island
- **WHEN** that roll is made after different numbers of draws by the cycle's own generator
- **THEN** it brings the same weather each time

## MODIFIED Requirements

### Requirement: Weather states
The manager SHALL hold one of: calm (scorching), trade-wind, squall, fog, hurricane. Transitions other than the squall are rolled per phase with chain-based weights; the squall comes from the squall pressure (see "Squall pressure"); a squall is announced 60 s early by a dark horizon line; a hurricane is announced one day early by an NPC.

When a phase begins and no weather is warned or still running its duration, the host picks the next weather among the `WeatherData` states whose trigger is the phase roll and that are allowed in that phase, by their weight for the chain family of the island the run is on (el-alisio): a state that lists chain families rolls only on those, and its family weight, where its data names the family, replaces its roll weight. With no island known (no run, or a client) every state rolls at its roll weight and a state limited to chain families does not roll. A state whose trigger is the pressure is never picked. Calm and the trade wind are in the phase roll. A squall, however it began, is warned at once (`weather_warned`, the horizon line shows), starts 60 s later, lasts 2 real minutes and is followed by the trade wind for 180 s and then calm (tarp-sail); no roll happens while a weather is warned or running. `weather_changed` is emitted on every change; what a squall does to fires, rafts, patrols and morale belongs to the capabilities that listen for it. Weather works the same with exactly 1 player.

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

#### Scenario: The roll leans by chain
- **GIVEN** the shipped weather
- **WHEN** the day phase's roll is weighed on a reef, on the coast cay, on the first sandbar and with no island known
- **THEN** the trade wind's chance is 1 in 4 on the reef, 0.25 in 3.25 on the coast cay, and none on the sandbar or with no island; on the dawn, dusk and night rolls it is none everywhere

### Requirement: Trade wind after the squall
The trade wind (`brisa`) SHALL be a `WeatherData` state that follows every squall for 180 s, and that the phase roll may also pick at the start of the day phase (08:00) on the chains whose families its data weighs: the reef at 1 and the coast cay at 0.25, against calm's 3; the first sandbar never rolls it (el-alisio). However it begins, it blows 180 s and is followed by calm. In the trade wind sails work, heat rises at ×1 and the sky is clear. The same holds with exactly 1 player.

#### Scenario: The wind the squall leaves
- **GIVEN** a squall running
- **WHEN** it ends
- **THEN** the weather is the trade wind, and 180 s later calm

#### Scenario: A reef morning
- **GIVEN** one offline player's run on a reef whose seed's dice for that morning fall in the trade wind's share, in calm with nothing warned
- **WHEN** the day phase begins at 08:00
- **THEN** the weather is the trade wind, and 180 s later calm

#### Scenario: Never on the sandbar's roll
- **GIVEN** a run on the first sandbar in calm weather
- **WHEN** any phase begins, on any day
- **THEN** the trade wind is never the roll

### Requirement: Weather label
While the weather is not a clear one, each peer's HUD SHALL show that weather's name from its data, in the session's language, in a small window of its own inside the day phase's band, overlapping no other HUD element: meters, day phase, teammates, compass needle, sign note, note label or crossing HUD. A clear weather in which sails work (the trade wind) names itself in the same window while no squall forecast is shown (el-alisio); any other clear weather shows none, and a new weather needs no script. The label only reads the sky. A solo player sees the same label.

#### Scenario: A solo player sees the squall named
- **GIVEN** one offline player on the sandbar, language Spanish, in calm weather
- **WHEN** a squall starts, and later ends
- **THEN** while it runs the HUD's weather window shows "Turbonada", and once calm returns the window is hidden

#### Scenario: English names it too
- **GIVEN** a session whose language is English, during a squall
- **WHEN** the HUD is drawn
- **THEN** the weather window shows "Squall"

#### Scenario: The label overlaps nothing
- **GIVEN** the run HUD of a co-op session with teammates, the compass needle and a sign note open, during a squall
- **WHEN** the weather window's rect is compared with every other top-band HUD element's rect, the teammate list's restyled place and the crossing HUD's band included
- **THEN** it intersects none of them and lies inside the day phase's band

#### Scenario: Every weather name fits
- **GIVEN** every weather in the content catalog that is not clear
- **WHEN** its Spanish and English names are measured in the HUD's glyphs
- **THEN** each fits inside the weather window

#### Scenario: The trade wind names itself
- **GIVEN** one offline player, language Spanish, in calm weather
- **WHEN** the trade wind starts with no squall forecast, and later gives way to calm
- **THEN** while it blows the weather window shows "Brisa" ("Trade wind" in English, inside the day phase's band), and once calm returns the window is hidden

#### Scenario: The forecast outranks the wind
- **GIVEN** the trade wind blowing
- **WHEN** a squall is forecast
- **THEN** the weather window reads the forecast's hint, and the squall's name once it falls
