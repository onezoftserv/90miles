# weather-daynight

## Purpose
Day-night cycle, weather states, tides and the hurricane boss.

## Requirements

### Requirement: Day cycle
A day SHALL last 12 real minutes: dawn 1, day 5, dusk 1, night 5. One in-game hour is 30 real seconds and the clock reads 06:00 when dawn starts, so the day phase runs 08:00–18:00, dusk 18:00–20:00 and night 20:00–06:00. `WeatherManager` drives a `CanvasModulate` color curve and emits `phase_changed`. (Clock added by survival-meters; `docs/GAME_DESIGN.md` §5.)

`WeatherManager` owns the only clock: it emits `phase_changed` when a phase begins and `day_started` when dawn begins, and every other system (survival-meters' day phase and 10:00–16:00 midday window included) reads the time of day, the in-game hour and minute, the phase and midday from it. The clock runs on the host and pauses with the tree. A `CanvasModulate` in each playable scene takes a colour per phase from data (`game/resources/day_cycle.tres`), blends from the previous phase's colour over the first seconds of each phase, and multiplies the current weather's tint; HUD layers are not tinted. With exactly 1 player (solo, offline) the clock runs the same way with no second peer, and the solo pause freezes it.

#### Scenario: Dusk arrives
- GIVEN a new day starting at dawn
- WHEN 6 real minutes pass
- THEN the phase is dusk and `phase_changed` was emitted

#### Scenario: Clock time
- **GIVEN** a new day starting at dawn
- **WHEN** 2.5 real minutes pass
- **THEN** the clock reads 11:00 and the phase is day

#### Scenario: Midday window
- **GIVEN** a new day starting at dawn
- **WHEN** 2 real minutes pass
- **THEN** the clock reads 10:00 and it is midday, and 3 real minutes later it reads 16:00 and it is no longer midday

#### Scenario: A full day
- **GIVEN** a new day starting at dawn
- **WHEN** 12 real minutes pass
- **THEN** `phase_changed` was emitted for day, dusk, night and dawn in that order, `day_started` was emitted once and the clock reads 06:00 of the next day

#### Scenario: Night tint
- **GIVEN** calm weather and the night colour from the day-cycle data
- **WHEN** the phase has been night for longer than the blend time
- **THEN** the scene's `CanvasModulate` colour is the night colour times calm's tint

#### Scenario: Solo pause freezes the clock
- **GIVEN** one player, offline, with the clock running
- **WHEN** they pause
- **THEN** the time of day does not change until they resume, and then it runs again from where it stopped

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

### Requirement: Effects
Each state SHALL apply the effects in `docs/GAME_DESIGN.md` §5 (heat multipliers, sail availability, fire extinguish, visibility, patrol behavior).

#### Scenario: Squall puts out fires
- GIVEN a lit fire on the beach
- WHEN a squall starts
- THEN the fire goes out within 5 s unless it is inside a structure

### Requirement: Tides
The tide SHALL be low or high as a pure reading of the day clock: it turns at the times of day listed in `tide_tuning.tres` (an even count, ascending, inside one day; four as shipped, so each day has two lows and two highs, the same every day). The host owns the clock and every client's follows it, so every peer reads the same tide and no message of its own is sent for it. On an island, low tide uncovers the tide band and dries the cave's inner chamber, and high tide floods both (`island-generation` "The tide band" and "The low-tide chamber"). A warning time before each turn, in steps, is part of the data. Tide pools that empty, the man o' war stranding, mangrove paths and beached boats floating are later work. With exactly 1 player offline the tide turns by the same clock.

#### Scenario: Two lows and two highs
- **GIVEN** the shipped turns (90, 270, 450 and 630 s since dawn, high at dawn)
- **WHEN** one day of 720 s is read second by second
- **THEN** a low begins twice and a high begins twice, and any time of day reads the same on day 2 as on day 1

#### Scenario: Tide turns low
- **GIVEN** high tide at 08:00 on an island, 1 player, offline
- **WHEN** the clock passes 09:00
- **THEN** the tide is low on that peer: the band reads as beach to the player, and the built layout's own terrain is unchanged

#### Scenario: A client reads the host's tide
- **GIVEN** a host and a client on one island with the clock at a low
- **WHEN** each peer's keeper reads its clock
- **THEN** both are at low tide with the same band, chamber and mark cells

#### Scenario: Bad turns are reported
- **GIVEN** a tuning with three turns, or turns out of order
- **WHEN** its problems are asked
- **THEN** one problem is listed

### Requirement: Hurricane boss
On the storm key, the hurricane SHALL run a scripted night: wind pushes entities 1 tile/s, water rises 3 tiles over 2 minutes, unsecured structures and items are destroyed, players behind the dune or inside the family house take no damage. After it, the wreck field respawns resources ×3.

#### Scenario: Sheltered behind the dune
- GIVEN the hurricane night has started with players behind the dune
- WHEN 2 minutes pass
- THEN the water has risen 3 tiles and those players have taken no damage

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
Calm and squall SHALL be `WeatherData` files in `game/resources/weather/` that pass the content validator. Every number of the clock's presentation, the roll and the squall pressure SHALL be read from data (`day_cycle.tres`, the weather files, `squall_pressure.tres`), so retuning never needs a script edit. Calm is scorching (heat ×2, clear sky); squall is a storm triggered by the pressure, warned 60 s early by the horizon line, lasting 120 s, followed by the trade wind (`brisa`, tarp-sail), which lasts 180 s and is followed by calm. The squall keeps a roll weight, which only the crossing reads for its own squall. The pressure's numbers and tint colours are provisional until a playtest (`docs/GAME_DESIGN.md` §5). The same data applies with exactly 1 player.

#### Scenario: Weather files validate
- **GIVEN** the content catalog
- **WHEN** the content validator runs
- **THEN** calm and squall load as `WeatherData` with no errors, squall triggered by the pressure, lasting 120 s with a 60 s horizon-line warning followed by the trade wind, and calm with a heat factor of 2

#### Scenario: The pressure data makes a squall certain
- **GIVEN** `squall_pressure.tres`
- **WHEN** it is read
- **THEN** it names the squall, its grace, rest, goals and forecast lead are above 0, and it lists a rise above 0 for every island that never falls from one island to the next

### Requirement: The shell's run uses the sky
A run started from the game shell (solo, host or joined client) SHALL run on the game's one sky: the same clock, climate, tint and horizon line as the playgrounds. Solo and the host start the clock at 06:00 (`docs/GAME_DESIGN.md` §5) when the run begins; a joined client runs it between the host's resyncs without restarting the day or rolling weather. Leaving or ending the run stops it. The tint SHALL cover the world view only. With exactly 1 player, offline, all of this holds.

#### Scenario: Solo run from the title
- **GIVEN** the title screen and no teammate
- **WHEN** the one player starts a solo run
- **THEN** the clock starts at 06:00 and advances, the player's body reads the sky's climate, the tint covers the world view and the horizon line is in the HUD, and returning to the title stops the clock

#### Scenario: Hosted and joined runs
- **GIVEN** a host in the lobby and a client that joined
- **WHEN** the host begins the run
- **THEN** the host's clock starts, and the client's session holds the same sky with weather rolls off, its clock runs between the host's resyncs (which only correct drift) and a client joining mid-run keeps the host's time of day

### Requirement: Weather label
While the weather is not a clear one, each peer's HUD SHALL show that weather's name from its data, in the session's language, in a small window of its own inside the day phase's band, overlapping no other HUD element: meters, day phase, teammates, compass needle, sign note, note label or crossing HUD. Clear weather shows none, and a new weather needs no script. The label only reads the sky. A solo player sees the same label.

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

### Requirement: A readable night and dusk
The day-cycle tints SHALL keep the world readable: at night the scene is dark, under half the day's brightness, but bright enough that the sand and the sea keep their value steps under the fire's pool; at dusk the tinted deep and shallow water stay blue, with blue their strongest channel, rather than teal. The tints stay provisional data (`docs/GAME_DESIGN.md` §5), and no rule reads them but the drawing. With exactly 1 player, offline, the night and dusk look the same.

#### Scenario: Dusk water stays blue
- **GIVEN** the day-cycle data and the sea's ramps
- **WHEN** the dusk tint is multiplied into the deep and the shallows ramps' base colours
- **THEN** each result's blue channel is greater than its green one

#### Scenario: Night is dark but readable
- **GIVEN** the day-cycle data in calm weather
- **WHEN** the night tint's luminance is computed (0.2126 r + 0.7152 g + 0.0722 b, as `Color.get_luminance` does)
- **THEN** it lies between 0.44 and 0.52, where the day tint's is 1

#### Scenario: A solo night on the sandbar
- **GIVEN** one offline player on the sandbar in calm weather, at night past the blend time
- **WHEN** the scene's tint is read
- **THEN** it is the night colour from the day-cycle data times calm's tint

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

### Requirement: No tint blend behind a fade
While the screen fade fully covers the screen, the `CanvasModulate` of the run SHALL take the current day phase's own colour (times the weather's tint) with no blend from the phase before, and SHALL keep it for the rest of that phase, so a phase that began or was still blending in the dark is not seen blending when the fade clears. From the next phase on the tint blends as before. This is drawing on this peer only: the clock, the phase and what the host sends are unchanged. Exactly 1 player, offline, sees the same.

#### Scenario: Covered at dawn
- **GIVEN** one offline player's run at the first second of dawn, the tint still blending from night
- **WHEN** the screen is covered by a fade and then cleared
- **THEN** the tint is dawn's own colour while covered and after, until the next phase begins

#### Scenario: No fade, no change
- **GIVEN** a run with no fade
- **WHEN** a phase begins
- **THEN** the tint blends from the previous phase's colour as before

### Requirement: Night darkness
In the dark phases of `light_tuning.tres` (the night) each peer's screen SHALL be darkened by `darkness` (0.8) everywhere except within `night_sight_tiles` (2.5) of that peer's own living player and within the pool of each lit fire (its company radius) and each lit light (lamp, torch, raft lamp, flare), with the dark coming on over `edge_tiles` in `edge_steps` hard steps and fading in and out over `fade_s` at the phase change. It is drawing only: the host never asks what a player could see, HUD layers are not darkened, and nothing a player may do changes. A lone player's screen follows the same rule.

#### Scenario: A lamp shows more than bare eyes
- **GIVEN** one offline player at night
- **WHEN** they take a lit chismosa in hand
- **THEN** the clear places are a 2.5-tile circle on the player and the lamp's 3.5-tile pool

#### Scenario: The dark forbids nothing
- **GIVEN** a pick-up 12 tiles from a player at night, in the dark
- **WHEN** the player's interaction reaches it
- **THEN** it is taken

### Requirement: The night goes faster while the party sleeps
While every living player on the island is asleep (dead players, players who left by a route and taken captives are not counted; a downed, captive or disconnected player is counted and is not asleep), the host SHALL run its simulation `sleep_rate` (6) times faster, and at the ordinary pace at every other time. The faster pace is one switch on the host's time, so the clock, the weather cycle and its warnings, the raid's delay, warning and length, the patrols' laps, the fires' burn and the meters all advance through the same seconds they would have taken awake, in the same fixed steps: no time of day is set, no phase is skipped and no schedule is moved. The pace returns to ordinary the moment any counted player is not asleep, and when the island is left. Clients are not sped up: they follow the host's state, and the host sends the sky when the pace returns to ordinary. A party of one is everyone: a lone sleeping player's night goes faster.

#### Scenario: Solo
- **GIVEN** one offline player asleep by a fire at night
- **WHEN** the host next steps
- **THEN** the pace is 6; when they get up it is 1

#### Scenario: The one clock
- **GIVEN** the pace at 6 on the host
- **WHEN** 30 frames pass
- **THEN** the game's one clock has run more than three times the wall time, by its own advance

#### Scenario: One awake
- **GIVEN** a host and a client at night by a fire, the client's player asleep and the host's awake
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player sleeps too it becomes 6

### Requirement: The tide band is drawn as the island's ground
The cells the tide uncovers SHALL be drawn by the island's own terrain art: as beach, with the island's shore foam where they meet water, while the tide is low, and as shallows while it is high. The island's ground SHALL be drawn again at each turn of the tide on every peer. Nothing but small wet marks is drawn over the band by the tide itself. Drawing changes nothing in the simulation.

#### Scenario: One player at low tide
- **GIVEN** one player offline on the sandbar at high tide
- **WHEN** the tide turns low
- **THEN** every cell of the band has a sand tile in the island's terrain view
- **AND** no flat square is drawn over the water

#### Scenario: The flood
- **GIVEN** the band drawn as sand at low tide
- **WHEN** the tide turns high
- **THEN** the band is drawn as it was before the ebb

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
