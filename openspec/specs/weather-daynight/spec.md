# weather-daynight

## Purpose
Day-night cycle, weather states, tides and the hurricane boss.

## Requirements

### Requirement: Day cycle
A day SHALL last 12 real minutes: dawn 1, day 5, dusk 1, night 5. One in-game hour is 30 real seconds and the clock reads 06:00 when dawn starts, so the day phase runs 08:00–18:00, dusk 18:00–20:00 and night 20:00–06:00. `WeatherManager` drives a `CanvasModulate` color curve and emits `phase_changed`. (Clock added by survival-meters; `docs/GAME_DESIGN.md` §5.)

`WeatherManager` owns the only clock: it emits `phase_changed` when a phase begins and `day_started` when dawn begins, and every other system (survival-meters' day phase and 10:00–16:00 midday window included) reads the time of day, the in-game hour and minute, the phase and midday from it. The clock runs on the host and pauses with the tree. A `CanvasModulate` in each playable scene takes a colour per phase from data (`game/resources/day_cycle.tres`), blends from the colour the previous phase ended on over the first seconds of each phase, and multiplies the current weather's tint. Dusk does not stand still: from its own colour it slides on to the data's `dusk_end` by the time the night begins. The screen shows a change of weather over seconds (art-pass "The weather's colour comes on in seconds"); HUD layers are not tinted. With exactly 1 player (solo, offline) the clock runs the same way with no second peer, and the solo pause freezes it.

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
- **THEN** the scene's `CanvasModulate` colour is the night colour times calm's tint, as before

#### Scenario: Solo pause freezes the clock
- **GIVEN** one player, offline, with the clock running
- **WHEN** they pause
- **THEN** the time of day does not change until they resume, and then it runs again from where it stopped

#### Scenario: Dusk slides
- **GIVEN** one offline player in calm weather as dusk begins
- **WHEN** the minute of dusk passes and the night begins
- **THEN** the tint darkens all the way, and in no half second does its luminance change by more than 0.05

### Requirement: Weather states
The manager SHALL hold one of: calm (scorching), trade-wind, squall, fog, hurricane. Transitions other than the squall are rolled per phase with chain-based weights; the squall comes from the squall pressure (see "Squall pressure"); a squall is announced 60 s early by a dark horizon line; the hurricane is never rolled and comes only on the storm key, warned from the party's landing (see "Hurricane boss").

When a phase begins and no weather is warned or still running its duration, the host picks the next weather among the `WeatherData` states whose trigger is the phase roll and that are allowed in that phase, by their weight for the chain family of the island the run is on (el-alisio): a state that lists chain families rolls only on those, and its family weight, where its data names the family, replaces its roll weight. With no island known (no run, or a client) every state rolls at its roll weight and a state limited to chain families does not roll. A state whose trigger is the pressure is never picked. Calm and the trade wind are in the phase roll. A squall, however it began, is warned at once (`weather_warned`, the horizon line shows), starts 60 s later, lasts 2 real minutes and is followed by the trade wind for 180 s and then calm (tarp-sail); no roll happens while a weather is warned or running, a squall or the hurricane included. `weather_changed` is emitted on every change; what a squall does to fires, rafts, patrols and morale belongs to the capabilities that listen for it. Weather works the same with exactly 1 player.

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

#### Scenario: No roll during the hurricane
- **GIVEN** the hurricane warned on the storm key, and later blowing
- **WHEN** a new phase begins in each case
- **THEN** no weather is rolled and no squall is warned

### Requirement: Effects
Each state SHALL apply the effects in `docs/GAME_DESIGN.md` §5 (heat multipliers, sail availability, fire extinguish, visibility, patrol behavior).

#### Scenario: Squall puts out fires
- GIVEN a lit fire on the beach
- WHEN a squall starts
- THEN the fire goes out after 5 s of it, under a roof too

### Requirement: Tides
The tide SHALL be low or high as a pure reading of the day clock: it turns at the times of day listed in `tide_tuning.tres` (an even count, ascending, inside one day; four as shipped, so each day has two lows and two highs, the same every day). The host owns the clock and every client's follows it, so every peer reads the same tide and no message of its own is sent for it. On an island, low tide uncovers the tide band and dries the cave's inner chamber, and high tide floods both (`island-generation` "The tide band" and "The low-tide chamber"). A warning time before each turn, in steps, is part of the data. Tide pools take a catch and lose it with the tide ("Tide pools follow the tide"), the mangrove's rim floods and dries ("The mangrove follows the tide") and a man o' war lies where the ebb leaves it; beached boats floating are later work. With exactly 1 player offline the tide turns by the same clock.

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
On the storm key (`storm_family`) the hurricane SHALL be the island's boss, a scripted storm run by the host on the one sky, the same for 1 to 4 players. When the party lands, the host warns the hurricane (`huracan`): it comes in after its warning (150 s), blows for its duration (240 s) and is followed by the trade wind (180 s), then calm. Every peer reads the warning and the storm from the synced weather (the weather sync carries the warning and the time left), so a client and a joiner, even one who joins mid-storm, see the same storm. The hurricane is never rolled and never comes on another island. While it is warned or blowing no other weather starts.

While it blows:
- **The dark.** The island is as dark as night under the storm's tint, whatever the clock says; the fire's pool and a player's own sight still light it.
- **The wind** pushes every exposed player downwind (player-movement "The hurricane's wind").
- **The harm.** Every exposed player loses health (survival-meters "The hurricane's harm").
- **The surge.** The sea climbs the island's land by rings, a ring being the land cells at the same Chebyshev distance from the island's built water: ring 1 at 40 s, ring 2 at 80 s and ring 3 at 120 s into the storm ("water rises 3 tiles over 2 minutes"), and goes back down, ring 3 at 180 s, ring 2 at 210 s and ring 1 at 240 s, when the storm ends. A flooded cell is shallows on every peer for movement and drawing while it is under; a player on it wades or swims, a pit on it shelters no one, a lit fire on it goes out and a pick-up that lay on it as it flooded is swept away (gone, on every peer) four seconds later, or as the water goes down if that is sooner, unless it floats (a tied bundle, a cooler), which stays where it lies. Until the edge of the sea has got to it and it has gone under (art-pass "The sea takes what it reaches") it can be picked up. When the water goes down the cell is the ground it was (the tide band follows the tide again).
- **What breaks.** When it comes in, every lit fire goes out (roofed or not), the host tears away every solar still and rain catcher (gone, on every peer, what they held with them), and smashes a raft that is not tied down (escape-routes "Tying the raft down"); a tied raft loses the hurricane's damage to a tied raft. Things lying on the ground stay unless the surge reaches them.
- **Shelter.** A player standing on a roofed cell (the family's house) or in a pit that is not under water is sheltered: no wind, no harm.

By the time it passes (the trade wind comes in), the host has laid again every pick-up of the island that refills after a squall, as a squall's end does, and every pick-up that refills after the hurricane (the wreck field's) at three times its laid count, each once and none before the surge's first fall ("What the storm leaves is uncovered"). The sea is closed to launches from the landing until the hurricane has passed (escape-routes "The sea closed by the hurricane"). A run that reaches the storm key again by a restart of the island gets its hurricane again. With exactly 1 player, offline, the lone player is warned, shelters, and waits it out the same way; nothing needs a teammate.

#### Scenario: Sheltered behind the dune
- **GIVEN** the hurricane night has started with players standing in pits dug in the dune
- **WHEN** 2 minutes pass
- **THEN** the water has risen 3 tiles and those players have taken no damage

#### Scenario: Solo waits the hurricane out in a pit
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they dig a pit in the dune and stand in it from 140 s after the landing until the hurricane has passed
- **THEN** the hurricane came in 150 s after the landing and blew 240 s; their health never fell from the storm; the trade wind followed; and the wreck field lies laid at three times its count

#### Scenario: Out in the open
- **GIVEN** one offline player standing on open scrub when the hurricane comes in
- **WHEN** the storm blows
- **THEN** they are pushed downwind and lose health every second they stay exposed, and a player who stays out the whole storm from full health dies of *el ciclón*

#### Scenario: The surge climbs and falls
- **GIVEN** the hurricane blowing on the storm key
- **WHEN** 120 s have passed, and later when the storm ends
- **THEN** at 120 s every land cell within 3 tiles of the built water is shallows and a fire lit on one of them is out; at the end every one of them is its own ground again

#### Scenario: A joiner during the storm
- **GIVEN** a host and a client on the storm key, 100 s into the hurricane, and a second client joining
- **WHEN** the joiner's island loads
- **THEN** it reads the hurricane blowing with the host's time left, its ground floods the rings the host's has, and it is pushed and sheltered by the same rules

#### Scenario: Never on another island
- **GIVEN** a run on a reef, a lighthouse key or the final bar
- **WHEN** the party lands and stays there
- **THEN** no hurricane is warned or blows

#### Scenario: Solo, a bundle on the first ring
- **GIVEN** one offline player who left a rope and a tied bundle on the storm key's first ring
- **WHEN** the surge floods it
- **THEN** the rope is gone within four seconds and the bundle is there

#### Scenario: Solo, in time
- **GIVEN** one offline player beside a rope on the first ring as the surge floods it
- **WHEN** they pick the rope up before the edge of the sea has got to it
- **THEN** the rope is theirs and the sea takes nothing from them

### Requirement: Weather sync
Weather state and phase SHALL be host-authoritative and synced to clients on change and on join.

The host sends the time of day, day, weather, the squall warning, the time left on the current weather and whether a squall is forecast to every client when it joins, whenever the phase or weather changes, a squall is warned or a forecast begins, and every 10 s in between. A client's clock runs between messages but never rolls weather and never builds pressure; it takes the host's values when they arrive, except that a phase or a weather that began on the client up to 3 s before the host's stays begun, and a weather that ended there up to 3 s before the host's stays ended (each change is told once), and ignores clock messages not sent by the host and values out of range. A state with no forecast value reads as no forecast. The pressure itself is never sent. With exactly 1 player (solo, offline) nothing is sent and the host's clock is the only one.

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

#### Scenario: A client a moment ahead
- **GIVEN** a client whose own count brought the hurricane in one second before the host's
- **WHEN** the host's message arrives with the hurricane still a second away
- **THEN** the hurricane goes on blowing on the client, which is told once that it came in and never that it passed

#### Scenario: A client far ahead
- **GIVEN** a client whose own count brought the hurricane in twenty seconds before the host's
- **WHEN** the host's message arrives
- **THEN** the client's sky goes back to the warning, its player does not say that the hurricane passed, and says it once when it does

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
While the weather is not a clear one and no countdown holds the window (ui-shell "A countdown is never covered"), each peer's HUD SHALL show that weather's name from its data, in the session's language, in a small window of its own inside the day phase's band, overlapping no other HUD element: meters, day phase, teammates, compass needle, sign note, note label or crossing HUD. A clear weather in which sails work (the trade wind) names itself in the same window while nothing else is shown there: a countdown, a squall forecast, the last tide's word or a norte level (el-alisio); any other clear weather shows none, and a new weather needs no script. The label only reads the sky. A solo player sees the same label.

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

### Requirement: A readable night and dusk
The day-cycle tints SHALL keep the world readable: at night the scene is dark, under half the day's brightness, but bright enough that the sand and the sea keep their value steps under the fire's pool; at dusk the tinted deep and shallow water stay blue, with blue their strongest channel, rather than teal. The tints stay provisional data (`docs/GAME_DESIGN.md` §5), and no rule reads them but the drawing. With exactly 1 player, offline, the night and dusk look the same.

#### Scenario: Dusk water stays blue
- **GIVEN** the day-cycle data and the sea's ramps
- **WHEN** the dusk tint, and the colour dusk ends on, are multiplied into the deep and the shallows ramps' base colours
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
The host SHALL keep a hidden squall pressure for the run. It starts at 0 when a run starts and does not rise for the data's grace time (240 s). After that it rises every second in which no weather is warned and no storm is falling (a squall, or the hurricane on the storm key), by the data's rise for the number of islands reached (0.14 a second on the first island up to 0.24 on the sixth and after). When it reaches its goal, a value between the data's two bounds (80 and 120) picked from the run seed and the squall's number, the squall is warned exactly as a rolled weather would be. When a storm starts (a squall, whatever began it, or the hurricane), the pressure returns to 0 and does not rise for the data's rest time (180 s) of open sky after the storm. So a run always gets a squall, never one at its start and never two in a row, and two runs with the same seed and the same journey get their squalls at the same times. A new run resets it. While weather rolls are off (`rolls_enabled` false: a client, or a test that freezes the weather) the pressure does not move. With exactly 1 player, offline, the pressure runs the same on the one sky; no rule here needs a teammate.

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

#### Scenario: The hurricane rests the pressure
- **GIVEN** a pressure near its goal when the hurricane is warned on the storm key
- **WHEN** the hurricane is warned, blows and passes
- **THEN** no squall is warned before the hurricane has passed and the rest time after it has gone by, and the pressure is 0 when the hurricane starts

### Requirement: Squall forecast
A squall SHALL be forecast before its horizon line. When the pressure is within the data's forecast lead (90 s) of breaking at its current pace, the sky's forecast flag goes up and `weather_forecast` is emitted once; the flag stays up through the warning and goes down when the squall starts. On every peer, when the flag goes up, that peer's own player, if standing, says one of the data's handwritten lines (4 to 10, Spanish with English beside, in Cuban voice) in a bubble only that peer sees, in the session's language and never the same line twice running (those that are not true under a norte, or only true under one, wait for their sky: "A squall over a norte"); a peer whose player cannot speak (downed, in a last stand, dead) reads the short hint on the notice row instead. A quiet rumble plays once. While the flag is up, the weather is clear and no countdown holds the window (ui-shell "A countdown is never covered"), the HUD's weather window reads the hint ("Viene agua" / "Rain coming"); once the squall falls it reads the squall's name, by the same rule. Nothing is said while a screen covers the run. The rumble is heard at once, but the words wait while somebody is talking to that player or another bubble is over them, and go unsaid once the forecast is over (ui-shell "Your own head waits its turn"). The forecast is drawing and sound only: it changes no meter and nothing in the simulation. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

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

#### Scenario: Solo, in the middle of a talk
- **GIVEN** one offline player with a talk open
- **WHEN** the forecast begins, and they close the talk 20 s later
- **THEN** the rumble plays as it begins, no bubble shows over the talk, and the line is said once it closes

### Requirement: No tint blend behind a fade
While the screen fade fully covers the screen, the `CanvasModulate` of the run SHALL take the current day phase's own colour (times the weather's tint, which is the sky's at once) with no blend from the phase before, and SHALL keep it for the rest of that phase, so a phase or a weather that began or was still blending in the dark is not seen blending when the fade clears; no rain that is over and no veil on its way is left either. From the next phase on the tint blends as before. This is drawing on this peer only: the clock, the phase and what the host sends are unchanged. Exactly 1 player, offline, sees the same.

#### Scenario: Covered at dawn
- **GIVEN** one offline player's run at the first second of dawn, the tint still blending from night
- **WHEN** the screen is covered by a fade and then cleared
- **THEN** the tint is dawn's own colour while covered and after, until the next phase begins

#### Scenario: No fade, no change
- **GIVEN** a run with no fade
- **WHEN** a phase begins
- **THEN** the tint blends from the previous phase's colour as before

### Requirement: Night darkness
In the dark phases of `light_tuning.tres` (the night) each peer's screen SHALL be darkened by `darkness` (0.8) everywhere except within `night_sight_tiles` (2.5) of that peer's own living player and within the pool of each lit fire (its company radius) and each lit light (lamp, torch, raft lamp, flare), with the dark coming on over `edge_tiles` in `edge_steps` hard steps. The dark comes down slowly, by the clock alone: a `dusk_share` of it over the last `dusk_s` seconds of the phase before, all of it by `close_s` seconds into the night, and it opens again over the first `open_s` seconds after it, never faster than `fade_s` for the whole of it. What a fade has covered SHALL come up as dark as its hour at once, as a run's first picture does, with no dark seen closing or opening behind it. While it closes the player's own circle closes too, from `dusk_sight_tiles` to `night_sight_tiles`. The player's own circle SHALL stay when they die (a lamp in the hand goes out with them): whole, until the screen of a run that is over has closed on them, and, where the others play on, going down in steps over `last_light_s` (1 second) before the view goes to somebody else. It is drawing only: the host never asks what a player could see, HUD layers are not darkened, and nothing a player may do changes. A lone player's screen follows the same rule.

#### Scenario: A lamp shows more than bare eyes
- **GIVEN** one offline player at night
- **WHEN** they take a lit chismosa in hand
- **THEN** the clear places are a 2.5-tile circle on the player and the lamp's 3.5-tile pool

#### Scenario: The dark forbids nothing
- **GIVEN** a pick-up 12 tiles from a player at night, in the dark
- **WHEN** the player's interaction reaches it
- **THEN** it is taken

#### Scenario: The night closes in
- **GIVEN** one offline player on an island in the last seconds of dusk
- **WHEN** the night begins and `close_s` seconds pass
- **THEN** the dark deepens and the circle closes a little at a time, and then they are `darkness` and `night_sight_tiles` exactly, until the dawn

#### Scenario: A peer that joins at dusk
- **GIVEN** a host in the last seconds of dusk
- **WHEN** a client joins
- **THEN** both screens are as dark as each other, for both read the same clock

#### Scenario: Solo, ashore at night
- **GIVEN** one offline player who lands on an island at 23:00, from a sea whose night is lighter
- **WHEN** the travel's fade clears
- **THEN** the island is as dark as its night from the first picture, and nothing is seen closing in

#### Scenario: Solo, a death at night
- **GIVEN** one offline player with nothing lit in the hand, downed at night, whose time runs out
- **WHEN** they die and the dark closes on them
- **THEN** the circle round them is as clear as the frame before, until the screen is shut

#### Scenario: A death among others
- **GIVEN** two players at night
- **WHEN** one of them dies and the other goes on
- **THEN** on the screen of who died the circle goes down in steps over a second

### Requirement: The night goes faster while the party sleeps
While every living player on the island is asleep (dead players, players who left by a route and taken captives are not counted; a downed, captive or disconnected player is counted and is not asleep; a player at the dominoes table counts as asleep, survival-meters "A night at the dominoes table"), the host SHALL run its simulation `sleep_rate` (20) times faster, or `table_rate` (6) while anyone is at the dominoes table, whose eyes are open, and at the ordinary pace at every other time. The whole night (300 s) goes by in 15 s of the player's time. While anyone alive is out on a crossing the pace SHALL be the ordinary one, whoever sleeps: they steer with their own hands. A player asleep in a bed is asleep at any hour (survival-meters "A day in the family's bed"), so a party that all sleeps, some in a bed and the rest the night's sleep, or all in a bed in daylight, goes faster too. A player in a siesta or waiting for the dark (survival-meters "Waiting for the dark") counts as asleep too, so a party that all rests by day lets the day go by at the same pace. The faster pace is one switch on the host's time, so the clock, the weather cycle and its warnings, the raid's delay, warning and length, the patrols' laps, the fires' burn and the meters all advance through the same seconds they would have taken awake, in steps of the world no longer than `longest_step_s` (0.1 s): the host takes more steps a second instead of longer ones, and the usual number again when the pace returns. No time of day is set, no phase is skipped and no schedule is moved. The pace returns to ordinary the moment any counted player is not asleep, and when the island is left. Clients are not sped up: they follow the host's state, and the host sends the sky when the pace returns to ordinary. What waits on a person or a line on the host keeps real seconds meanwhile (coop-networking "Rest on every peer"). A party of one is everyone: a lone sleeping player's night goes faster, and so does a lone player's day in a bed (720 s of the clock in 36 s).

#### Scenario: Solo
- **GIVEN** one offline player asleep by a fire at night
- **WHEN** the host next steps
- **THEN** the pace is 20; when they get up it is 1

#### Scenario: Solo, no longer steps
- **GIVEN** one offline player asleep, the pace 20
- **WHEN** the host steps the world
- **THEN** no step is longer than 0.1 s of the clock, and once they are up the world takes its usual 60 steps a second

#### Scenario: A friend at sea
- **GIVEN** two players, one alone on the raft in a crossing and the other asleep by a fire
- **WHEN** the host steps
- **THEN** the pace is 1 until the crossing ends, and then 20

#### Scenario: The one clock
- **GIVEN** the pace at 20 on the host
- **WHEN** 30 frames pass
- **THEN** the game's one clock has run more than three times the wall time, by its own advance

#### Scenario: One awake
- **GIVEN** a host and a client at night by a fire, the client's player asleep and the host's awake
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player sleeps too it becomes 20

#### Scenario: Solo in the bed at noon
- **GIVEN** one offline player asleep in the family's bed at noon
- **WHEN** the host next steps
- **THEN** the pace is 20, and it is 1 again when they get up

#### Scenario: Solo at the table
- **GIVEN** one offline player at the dominoes table with a companion at night
- **WHEN** the host next steps
- **THEN** the pace is 6; when the game breaks up it is 1

#### Scenario: One plays, one sleeps
- **GIVEN** a host and a client at night, the host's player at the dominoes table with a companion and the client's player asleep by the fire
- **WHEN** the host next steps
- **THEN** the pace is 6

#### Scenario: One waits, one works
- **GIVEN** a host and a client by day with the raft ready, the client's player waiting for the dark and the host's on their feet
- **WHEN** time passes
- **THEN** the pace stays 1; when the host's player waits too it becomes 20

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

### Requirement: The last tide
On an island whose chain's land is submerged at high tide (`ChainData.submerged_at_high_tide`), the island's tide keeper SHALL flood the land instead of turning the day's tide: the island has no tide band and no chamber; each land cell's ring is its Chebyshev distance to the nearest water of the built terrain; at the steps `TideTuning.flood_at` lists, as fractions of the chain's `time_limit_s` counted from the island's furnishing on the host's own clock (which stops while the tree is paused), step k of n turns every land cell of ring k or less into shallows on the live ground, and the last step turns every land cell. The built layout's terrain never changes. The host sends each step to every client and to a joiner with its join state, and every peer applies it to its own live ground, so bodies, the terrain art and the creatures' grids follow. On the host a lit fire on a flooded cell goes out. Pick-ups stay where they lie. A player on a flooded cell swims. With exactly 1 player offline the steps come by the same clock and nothing is sent.

#### Scenario: The bar floods ring by ring
- **GIVEN** a final bar, 1 player offline, the shipped steps (0.5, 0.75, 1.0) of 360 s
- **WHEN** 179 s, then 181 s, then 271 s, then 361 s have passed since the island was furnished
- **THEN** no sand is under water at 179 s; at 181 s every ring 1 cell is shallows and every other sand cell is beach; at 271 s rings 1 and 2 are shallows; at 361 s no beach is left on the live ground, and the built terrain still has all its sand

#### Scenario: A paused tree holds the tide
- **GIVEN** a solo player on a final bar, 100 s after landing
- **WHEN** the run menu pauses the tree for 300 s of wall time
- **THEN** the tide's clock still reads 100 s and no ring has flooded

#### Scenario: A fire goes out under the tide
- **GIVEN** a lit fire on a ring 1 cell of a final bar, on the host
- **WHEN** the first step floods ring 1
- **THEN** the fire is out

#### Scenario: A client reads the host's flood
- **GIVEN** a host and a client on a final bar
- **WHEN** the host's tide reaches its second step
- **THEN** the client's live ground has rings 1 and 2 under water and the same cells as the host's

#### Scenario: Other islands keep the day's tide
- **GIVEN** a reef island and a rocky key
- **WHEN** their tide keepers are made
- **THEN** each has its tide band and turns with the day clock, and neither floods

### Requirement: Lightning comes with the storm key's storms
Lightning SHALL be a weather hazard (`rayos`) that comes with the storms its data lists (the hurricane and the squall), only on islands of the chain families it lists (the storm key). From 30 s before such a storm comes in until it passes, the host strikes once every 9 to 15 s (12 s, a quarter either way), on dice of its own seeded by the run seed and the island, so the same run strikes at the same seconds. No other island ever gets it. With exactly 1 player, offline, the same rule holds.

#### Scenario: The hurricane brings lightning
- **GIVEN** one offline player landing on the storm key
- **WHEN** the hurricane is warned and comes in 150 s later
- **THEN** no strike falls in the first 120 s of the warning, the first strike is marked between 9 and 15 s after the strikes begin, and strikes keep falling 9 to 15 s apart until the hurricane passes, then stop

#### Scenario: A squall elsewhere is only a squall
- **GIVEN** a squall that comes in on a reef island
- **WHEN** it runs its course
- **THEN** no strike is marked or falls

#### Scenario: Same run, same strikes
- **GIVEN** two runs on the same seed and a third on another, each on the storm key with one player sheltered
- **WHEN** each hurricane runs its course
- **THEN** the first two strike at the same seconds and the third at others

### Requirement: A strike seeks the tallest point near a player out in the storm
Each strike SHALL pick, by the host's dice, one exposed player: on the island, on their feet, under no roof and in no dry pit, not crouched and not diving. If a standing POI that draws lightning (the casuarina grove) stands within 3 tiles of them, the bolt goes to that POI; otherwise it goes to where the player stands. With nobody exposed, the bolt goes to such a POI if the island has one, else to open land at least 6 tiles from every player.

#### Scenario: The player is the tallest point
- **GIVEN** one offline player standing on open sand during the hurricane, 10 tiles from the grove
- **WHEN** a strike is marked
- **THEN** it is marked where the player stands

#### Scenario: The grove draws the bolt
- **GIVEN** one offline player standing 2 tiles from the casuarina grove during the hurricane
- **WHEN** a strike is marked
- **THEN** it is marked on the grove, not on the player

#### Scenario: Nobody out
- **GIVEN** every player in the family's house during the hurricane
- **WHEN** a strike is marked
- **THEN** it is marked on the grove, and no player loses health when it falls

#### Scenario: A crouched player is not picked
- **GIVEN** two players out in the hurricane, one crouched and one standing
- **WHEN** a strike is marked
- **THEN** it is marked where the standing player is

### Requirement: A strike is marked before it falls
Every strike SHALL be marked on the ground at its spot, on every peer, for the hazard's tell (1.5 s) before the bolt falls there. The bolt falls on the marked spot whoever has moved since. A player who steps more than a tile away, crouches or reaches shelter in that time is not struck.

#### Scenario: Stepping away
- **GIVEN** one offline player out in the hurricane, with a strike marked at their feet
- **WHEN** they walk 2 tiles away before the tell ends
- **THEN** the bolt falls on the marked spot and they keep their health

#### Scenario: The mark is the warning
- **GIVEN** a strike marked during the hurricane
- **WHEN** 1.4 s pass
- **THEN** the bolt has not fallen, and it falls by 1.5 s

### Requirement: Stay low
When a bolt falls, every exposed player standing within a tile of its spot SHALL be struck (survival-meters "The lightning's harm"). A player who is crouched or diving, or who is sheltered, SHALL NOT be struck, however close. A downed player is never struck.

#### Scenario: Crouching under the mark
- **GIVEN** one offline player with a strike marked at their feet
- **WHEN** they crouch before the tell ends and stay crouched while it falls
- **THEN** they keep their health

#### Scenario: Standing under the mark
- **GIVEN** one offline player with 100 health and a strike marked at their feet
- **WHEN** they stand still until it falls
- **THEN** they have 80 health and the cause of the loss is `lightning`

#### Scenario: Under the trees
- **GIVEN** one offline player standing beside the casuarina grove when a strike marked on the grove falls
- **WHEN** the bolt falls
- **THEN** they lose 20 health

### Requirement: Lightning on every peer
The host SHALL decide every strike and tell every client when it is marked and when it falls, so each peer marks and draws the same spot at the same moment. A client's crouch counts as the host reads it from the client's movement. A peer that joins mid-storm sees the strikes from then on and none from before. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client sees the host's strike
- **GIVEN** a host and a client on the storm key during the hurricane, the client's player out on the sand
- **WHEN** a strike is marked at the client's player and falls
- **THEN** the client marks and draws it at the same spot, and the client's player loses 20 health on both peers

#### Scenario: A crouched client
- **GIVEN** the same, with the client's player crouched when the bolt falls
- **WHEN** the bolt falls
- **THEN** the client's player keeps their health on both peers

### Requirement: A strike that falls close is said once
The first bolt that falls within 6 tiles of a player on an island SHALL make that player say, once on that island, a line that teaches the counter ("¡Ñó, cayó cerquita! Pa'l piso, pa'l piso." / "Ñó, that one landed close! Get down, get down."), over their head on their own peer only, or on the notice row when they live but cannot speak; the dead are told nothing (ui-shell "The clocks of the shore on show").

#### Scenario: Once on the island
- **GIVEN** one offline player out in the hurricane
- **WHEN** three bolts fall within 6 tiles of them
- **THEN** they say the line once

### Requirement: The last tide on a variant
An island whose chain is submerged at high tide SHALL flood by rings whatever its ground: on the buoy the sea climbs the deck from its rim as it climbs the bar from its edge, so the rim goes under at the first step (180 s), all but the middle at the second (270 s), and the whole deck at the last (360 s), when the raft leaves. A variant MAY carry its own lines and weather-window hints for the steps. Where it carries them, each player says the variant's line and the weather window shows the variant's hint at each step, and otherwise the tuning's. With exactly 1 player, offline, the same steps come at the same times and are said by that player.

#### Scenario: Solo, the deck floods
- **GIVEN** exactly one offline player on a pinned buoy
- **WHEN** 180 s, then 270 s, then 360 s pass on the host's clock from the landing
- **THEN** the deck's rim reads as shallows after the first step, every deck cell but the middle after the second, and at the last the raft leaves with the player on board

#### Scenario: The buoy's own lines
- **GIVEN** a buoy's first flood step
- **WHEN** it comes
- **THEN** the player's line and the weather window's hint are the buoy's (about the swell over the deck), not the bar's

### Requirement: A moonlit night at sea
In the dark phases each peer's player who rides a crossing under way SHALL have the sea's night instead of the island's: the screen darkened by `sea_darkness` (0.45) and clear within `sea_night_sight_tiles` (6) of the player. Through it these SHALL be clear: each rock, debris and floating piece on the crossing's sea, to half its width plus `glint_tiles` (0.75); the cutter's hull and the band its beam lays down the sea while it is on the sea; and the last crossing's shore lights the player sees (the true lights, and the false ones while they are believed). On an island, or once the crossing has ended, the island's night applies; but whoever has landed and watches a friend still at sea SHALL see the sea's night, as that friend does. It is drawing only: nothing is sent, the host never asks what a player could see, a glint is not a light for any rule, and the lookout's early call is unchanged. Of the lights clear of the dark, the screen SHALL keep the player's own sight, the fires and the lamps before any glint, and only those whose pool reaches the screen count toward its limit. A lone rider's screen follows the same rule.

#### Scenario: Solo, a rock at night
- **GIVEN** one offline player at night, riding a raft, a rock coming down a lane 4 tiles east of the deck
- **WHEN** the rock enters the sea at its north edge
- **THEN** the screen is at the sea's darkness, the rock is clear of it with its margin, and the player's clear circle is 6 tiles

#### Scenario: A taken piece glints no more
- **GIVEN** a floating piece glinting on the sea at night
- **WHEN** a rider takes it
- **THEN** it no longer glints

#### Scenario: The cutter's sweep at night
- **GIVEN** a lone rider at night and the cutter in its sweep
- **WHEN** the screen is drawn
- **THEN** the cutter's hull and points down its beam's band are clear of the dark

#### Scenario: Back on an island
- **GIVEN** a player who has landed at night
- **WHEN** the crossing has ended
- **THEN** the screen fades to the island's darkness and 2.5-tile sight

#### Scenario: A lamp is never crowded out
- **GIVEN** a rider at night with a lit lamp and more glints on the sea than the screen can hold
- **WHEN** the screen is drawn
- **THEN** the lamp's pool is clear and the glints past the limit are the ones left out

### Requirement: El norte
On an island at ramp stage 1 or later (island 3, the first reef, and every island after it), the sea SHALL build with the party's stay there: the seconds with a raft on the beach that la-vigilancia counts (`CreatureWorld.stay_s`; the time it takes to build a raft does not count, a raft beached on landing counts from the landing; the waits the game itself asks for, for the dark and for the hurricane to pass, do not count). The norte level is the number of thresholds in the data (`norte_tuning.tres` `after_s`, rising: 120, 240 and 360 s) the stay has reached, from 0 (calm) to the number of thresholds; islands before the first reef never build. For a party of more than one, every threshold comes later by the data's `party_stretch` (0.5) of it for each player past the first, counted from the players alive when the island began (a death on the island does not bring the norte on sooner): four players' levels come at 300, 600 and 900 s. The host writes the level on the sky (`WorldSky.norte`) whenever it changes, and the sky's state carries it to clients under the optional key `norte` (a host state without it reads 0; one whose value is not an integer is refused). A new island, a restarted one included, starts at 0. Ashore only the grey sky reads it ("The norte's grey sky"): no meter or creature does. With exactly 1 player, offline, the same holds.

#### Scenario: Solo on a reef
- **GIVEN** one offline player on island 3 with a raft on the beach
- **WHEN** the stay reaches each threshold
- **THEN** the sky's norte level is 1, then 2, then 3

#### Scenario: Four players get longer
- **GIVEN** four players on island 4 with a raft on the beach
- **WHEN** the stay reaches 240 s, then 300 s, then 600 s
- **THEN** the norte level is 0 at 240 s, 1 at 300 s and 2 at 600 s

#### Scenario: Never on the coast
- **GIVEN** a solo player on the sandbar or the coast cay
- **WHEN** the stay passes every threshold
- **THEN** the norte level stays 0

#### Scenario: A client hears it
- **GIVEN** a host whose sky's norte level is 2
- **WHEN** a client applies the host's sky state
- **THEN** the client's sky reads level 2; a state without the key reads 0

#### Scenario: A new island is calm
- **GIVEN** a party that left island 4 at norte level 2
- **WHEN** island 5 begins
- **THEN** the level is 0

#### Scenario: Solo, after the hurricane
- **GIVEN** a solo player, offline, on the storm key with a tied raft
- **WHEN** the hurricane has passed and the trade wind comes in
- **THEN** the norte level is 0, the weather window reads "Brisa" and a raft launched now is rolled at the island's own stage

### Requirement: The norte's grey sky
From the cloud level in the data (`norte_tuning.tres` `cloud_from_level`, 2) the sky SHALL close over: while the norte level on the sky is at it or above, a solar still and a drying rack count no sun (`crafting-inventory` "The solar still", "Drying rack"; they keep what they counted), and the sky's CanvasModulate colour is multiplied by the data's `cloud_tint` (drawing only). Below the cloud level, and on a new island, the sun is as before. Clients read the level from the sky's state, so they draw the same sky. The solar charger, too, SHALL be refused under it, with its line on having no sun (`crafting-inventory`). Nothing else reads the grey sky: no meter, creature, crossing or other structure; but the patrol boat that would stop to swim does not anchor under it (island-generation "The patrol that stops"), and Caridad asks for no star (npcs-dialogue "Caridad asks at night"). With exactly 1 player, offline, the same holds.

#### Scenario: Solo's still under the grey sky
- **GIVEN** one offline player's still on a reef in clear day
- **WHEN** the norte reaches level 2
- **THEN** the still counts no sun, the screen is greyed by the cloud tint, and at level 1 or 0 it counted and the screen was as before

#### Scenario: A rack under the grey sky
- **GIVEN** a drying rack with raw fish hung at norte level 2 in clear day
- **WHEN** twice the fish's drying time passes
- **THEN** the fish is not dry

#### Scenario: Solo's charger under the grey sky
- **GIVEN** one offline player with the solar charger in hand on a reef, by day, in a calm weather
- **WHEN** the norte is at level 2 and they try to charge
- **THEN** it is refused for having no sun, and at level 1 it charges

### Requirement: Telling the norte
When the norte level on the sky a peer holds rises, that peer's own player, if standing, SHALL say the new level's handwritten line (one per level, Spanish with English beside, in Cuban voice: level 1 says clouds are coming, level 2 that the sky has closed and no water comes from the sun; a level that comes by night may have a line of its own, and level 2's has: it speaks of the moon and of tomorrow's still, and never of a sun that is not up) in a bubble only that peer sees, in the session's language; a peer whose player cannot speak (downed, in a last stand, dead) reads the level's short hint on the notice row instead. A far rumble plays once per rise, at once. The words wait while somebody is talking to that player or another bubble is over them, or while their screen is covered (ui-shell "The sky's words wait for open eyes"), and those of the first two levels, which tell of its clouds, wait for the rain to stop as well ("No clouds on their way under a downpour"); what still waits when the player leaves the island goes unsaid; a higher level that comes meanwhile is said in their place. A fall (a new island) says nothing. While a level holds and the weather is clear with no squall forecast, the HUD's weather window reads the level's hint ("Mar picado", "Norte nublado", "Norte duro" / "Choppy sea", "Overcast norte", "Hard norte"); a countdown (ui-shell "A countdown is never covered"), a squall's name, the squall forecast's hint and the last tide's word come first. Nothing is said while a screen covers the run. Telling is drawing and sound only. With exactly 1 player, offline, the one player says the line; nothing here needs a teammate.

#### Scenario: Solo hears the sea build
- **GIVEN** one offline player whose island's norte level goes from 0 to 1
- **WHEN** the HUD reads the sky
- **THEN** the player says level 1's line once, the rumble plays once, the weather window reads "Mar picado" and no meter changed

#### Scenario: A downed player
- **GIVEN** a solo player who is downed
- **WHEN** the level rises
- **THEN** no bubble shows, the rumble plays and the notice row reads the level's hint

#### Scenario: Solo, the sky closes at night
- **GIVEN** one offline player at 22:00
- **WHEN** the level goes from 1 to 2
- **THEN** the player says a line about the moon or the stars and tomorrow's still, and nothing about the sun

#### Scenario: Solo, in a downpour
- **GIVEN** one offline player under a squall
- **WHEN** the level goes from 1 to 2, and the rain stops a minute later
- **THEN** the rumble plays as the level rises, and the line is said when the rain has stopped

### Requirement: Reading the norte ahead
`NorteTuning` SHALL tell the seconds of stay still to go before a norte level comes on an island at a ramp stage for a party size (`seconds_to`): 0 for level 0 or once the stay has reached the level's threshold (with the party stretch), INF on an island before `from_stage` or for a level past the last threshold, and otherwise the level's stretched threshold less the stay. `seconds_to_clouds` gives the same for `cloud_from_level`, and INF when the tuning has no cloud level. They agree with `level_for`: at the returned stay the level has come, and one second before it has not. They change no rule of the game. With exactly 1 player, offline, the same holds.

#### Scenario: Solo before the grey sky
- **GIVEN** the standard tuning (level 2 at 240 s), one player, island 3
- **WHEN** the stay is 100 s
- **THEN** `seconds_to(2, 100, 1, 1)` and `seconds_to_clouds(100, 1, 1)` are 140

#### Scenario: Never on the coast
- **GIVEN** the standard tuning
- **WHEN** the island is at ramp stage 0
- **THEN** `seconds_to(1, 0, 0, 1)` is INF

### Requirement: The heat dome
On reef islands, and on the crossing out of one, by day, the weather roll SHALL sometimes bring the heat dome: a clear, windless sky in which heat rises as in the calm and thirst drains at the weather's thirst factor by day for a player out of the water, shaded or not. Swimmers and the night SHALL drain as before. Each player SHALL say once that it is a heat dome when it starts, or, under a norte's grey sky, that the day is muggy with its clouds and all.

#### Scenario: A lone player on a reef morning under the heat dome
- **GIVEN** one offline player on a reef island when the heat dome starts
- **WHEN** they stand in the shade by day
- **THEN** their thirst drains twice as fast as under the calm, and they said it is a heat dome

#### Scenario: Never off the reef
- **GIVEN** the sandbar, the coast cay, the mangrove, or the crossing out of any of them
- **WHEN** the day's weather is rolled
- **THEN** the heat dome is never the roll

#### Scenario: Under the norte
- **GIVEN** one player, offline, whose norte has closed the sky
- **WHEN** the heat dome starts, ashore or at sea
- **THEN** they say that one sweats today clouds and all, and nothing of the shade

### Requirement: The red tide
On about one run in five, decided by the run seed, the reef islands SHALL carry a red tide for the party's stay: eating oysters, fish (raw or cooked), lobster or conch there SHALL poison on a 60% roll, while crabs, eggs, coconuts and fruit stay safe. Each player SHALL hear, once on each island that has it, that the water smells of it: the words SHALL name fish, oysters, conch and lobster and speak of this cay, not of a day. Any other island SHALL be clear of it, and nothing SHALL be said there.

#### Scenario: A lone player lands on a red reef
- **GIVEN** one offline player on a red-tide run reaching a reef island
- **WHEN** they eat a cooked fish and the roll lands
- **THEN** they are fed and poisoned, and they said the water smells of the red tide

#### Scenario: The next island is clean
- **GIVEN** the same run, the party lands on an island that is not a reef
- **WHEN** they eat a cooked fish
- **THEN** the tide's poison never rolls

#### Scenario: Two red reefs, one after the other
- **GIVEN** one offline player who heard of the red tide on a reef and lands on another reef
- **WHEN** they come ashore
- **THEN** they say it again, for this cay

### Requirement: The king tide
On about one run in four, decided by the run seed, the sandbar SHALL be under a king tide for the party's stay: each day from 15:00 to 03:00 (half of the day) every sand cell more than one tile from a palm, the hut, the bench, the raft's site, the chest, a drinking spot or a tide pool SHALL be shallow water on every peer, and the low tide SHALL not uncover the shore in that time. As it comes in, what lies on the flooded sand (pick-ups, a pit's stash) SHALL wash away, each pick-up as the edge of the water gets to it (art-pass "The sea takes what it reaches") and all of them for good four seconds after 15:00, except what floats (a tied bundle, a cooler), which stays where it lies. Each player ashore SHALL hear it coming once before each king tide, after any screen that is over the run, in words that are true at that hour: the first time on an island the full moon was last night, and from the second on the tide comes again (`marea_viva_again`), with no word of last night; whoever is dead or down reads only that it comes (ui-shell "The clocks of the shore on show"). Any other island and any other run SHALL be unchanged.

#### Scenario: A lone player keeps their things by the palms
- **GIVEN** one offline player on a king-tide run on the sandbar, with a rope left on open sand and another by a palm
- **WHEN** the king tide comes in at 15:00
- **THEN** the open sand is water, the rope on it has gone under as the edge got to it and is gone, and the rope by the palm is still there

#### Scenario: The sand comes back
- **GIVEN** the same island under the king tide
- **WHEN** 03:00 comes
- **THEN** the ground is as it was built

#### Scenario: Solo, the moon was last night
- **GIVEN** one offline player on that island, early in the afternoon
- **WHEN** the king tide is about to come in
- **THEN** they say that the moon was full last night and that what is loose on the sand goes up by the palms

#### Scenario: Solo, already at sea
- **GIVEN** the same player on a raft that left the sandbar before midday
- **WHEN** the king tide is about to come in there
- **THEN** they say nothing of it

#### Scenario: Solo, the second day of it
- **GIVEN** the same player, still on that island the next morning
- **WHEN** the king tide is about to come in again
- **THEN** they say that it comes again, that things go up by the palms, and nothing of last night's moon

### Requirement: Nothing is built on tidal ground
The sand the low tide uncovers (the tide band) SHALL refuse every build site and ground craft at every hour. On a run with the king tide, the sandbar's flood ground SHALL refuse them too for the whole run. Other runs SHALL build there freely.

#### Scenario: A lone player at low tide
- **GIVEN** one offline player on the sandbar at low tide, the band uncovered
- **WHEN** they try to make a fire on the band
- **THEN** it is refused, and the dry beach beside the band still takes it

#### Scenario: A king-tide run
- **GIVEN** a solo run with the king tide, on the sandbar before midday
- **WHEN** the player tries to build on ground the flood will cover
- **THEN** it is refused

### Requirement: The king tide on the creatures' grids
The creatures' grids SHALL take the king tide's cells as water while it is in and as the island's ground once it goes out. A creature left on a cell it cannot use SHALL be moved to the nearest one it can, as with the tide band.

#### Scenario: The flood comes in
- **GIVEN** a king-tide run's sandbar with the creatures' grids bound
- **WHEN** the king tide comes in and then goes out at 03:00
- **THEN** the grids hold its cells as shallows, then as dry ground again

### Requirement: The king tide stays on its own island
Only an island whose layout the king tide covers SHALL have flood ground, even while the run's king-tide flag is still set.

#### Scenario: The next island
- **GIVEN** a solo run with the king tide, its flag still set as the coast cay is laid out at midday
- **WHEN** the coast cay's tide is made
- **THEN** it has no flood ground and does not flood

### Requirement: Tide pools follow the tide
Each time the tide turns low and no king tide holds the water in, each tide pool not already holding its catch SHALL roll `pool_catch_chance` (0.2) and, on a hit, hold one raw crab to pick up. When the tide turns high, every catch left in a pool SHALL be taken back: it goes down in its pool (art-pass "The sea takes what it reaches") and is gone four seconds after the turn. A crab that a player set down in a pool is not a catch and stays.

#### Scenario: A lone player at low tide
- **GIVEN** one offline player on the sandbar, and every pool's roll a hit
- **WHEN** the tide turns low
- **THEN** each pool holds one raw crab, and when the tide turns high the ones not picked up go down in their pools, in steps, and are gone

#### Scenario: The king tide
- **GIVEN** a king-tide run's sandbar while the flood is in
- **WHEN** the clock's low tide comes
- **THEN** no pool holds a catch

### Requirement: The mangrove follows the tide
On an island with mangrove, the mangrove cells beside the sea (within `mangrove_flood_tiles`, 1) SHALL be wading water at high tide and under a king tide, and roots again at low tide. Cells within a tile of anything standing on the island, a route's start or a POI SHALL keep their roots. The creatures' grids SHALL follow, and nothing SHALL be built on the rim.

#### Scenario: A lone player on the mangrove key
- **GIVEN** one offline player on the mangrove key at high tide
- **WHEN** the tide turns low and then high again
- **THEN** the rim is shallows, then roots, then shallows, and the creatures' grids read the same

#### Scenario: Other islands
- **GIVEN** an island with no mangrove
- **WHEN** its tide is made
- **THEN** it has no rim

### Requirement: The tide mark and the chamber have art
The tide mark SHALL be drawn as a staff of its own, taller than a person, standing on its cell and sorted among the people by its feet, with the waterline climbing its painted face and the warning ticks beside it. The cave's chamber SHALL be drawn with its own 16x16 floor, dry at low tide and flooded at high tide. The water rising as the turn comes SHALL still be drawn over it. Both SHALL be own work in master palette colours, read from the structures' art data.

#### Scenario: A lone player at the cave
- **GIVEN** one offline player on a reef with a chamber
- **WHEN** the tide turns from low to high
- **THEN** the chamber's floor goes from the dry frame to the flooded one, and the mark's waterline climbs its staff

#### Scenario: A lone player beside the staff
- **GIVEN** one offline player on a reef with a tide mark
- **WHEN** they walk past its north side and then past its south side
- **THEN** they are drawn behind the staff and then in front of it, and nothing of it blocks them

### Requirement: The secret cay's sea starts calm
Reaching the secret cay SHALL set the norte to 0 on every peer, as reaching any new island does, though no creature lives there to count the stay.

#### Scenario: Solo, after a long stay
- **GIVEN** a solo player who left a reef at norte level 3
- **WHEN** they land on the secret cay
- **THEN** the level is 0: the still and the rack get sun, and the crossing off the cay is no rougher for the reef's norte

### Requirement: The fog's edge
The fog on screen SHALL close in banks: from half the player's sight outwards grey rises in whole dithered steps, pushed in and out by banks that lie on the ground and drift, so the edge is no ring; at the end of the sight it is thick enough that nothing shows through. Past it the banks differ in shade only. Each peer draws its own; nothing in the simulation reads it. With exactly 1 player, offline, it is the same.

#### Scenario: Walking in fog
- **GIVEN** one offline player in fog, seeing 8 tiles
- **WHEN** they walk along a shore
- **THEN** the ground near them is clear, tongues of grey cross it further out as they pass, and beyond 8 tiles there is only grey

### Requirement: Fog
Fog (`neblina`) SHALL be a phase-roll weather of the dawn and night phases, weighed by chain family: 1 in 10 on the coast cay, 1 in 3 on the mangrove, 1 in 5 on the reef and the rocky key, 1 in 4 on the lighthouse key and the shipwreck, and never on the sandbar, the storm key, the final approach or with no island known. It SHALL be warned 15 s, last 120 s and give way to calm. The same holds with exactly 1 player.

#### Scenario: When and where it rolls
- **GIVEN** the shipped weather
- **WHEN** the dawn and night rolls are weighed on a reef, on the mangrove and on the sandbar
- **THEN** fog's chance is 1 in 5, 1 in 3 and none, and in the day and dusk rolls it is none everywhere

### Requirement: What fog hides
While fog holds, no creature SHALL use sight: no searchlight is on, and no boat or soldier spots a player, a light, a flare or a launch by sight. It SHALL NOT count as a clear sky, binoculars see nothing through it, heat does not rise, and neither the solar still nor the drying rack counts its sun. The player says one line when it starts. The same holds with exactly 1 player.

#### Scenario: One offline player's still in the fog
- **GIVEN** one offline player's still and drying rack in the sun
- **WHEN** fog comes in
- **THEN** neither counts sun until it lifts

### Requirement: Fog on screen
Each peer SHALL draw the fog round the body it watches: through the warning, grey creeps in from the screen's edges; while it holds, only the weather's `visibility_tiles` (8) are clear; over its last 8 s it opens again. A weather warned while the fog holds leaves it closed until that weather starts. It draws in the tinted world, over the actors and under the HUD, and changes nothing in the simulation. A peer that joins in fog sees it as the others do.

#### Scenario: One offline player sees it come and go
- **GIVEN** one offline player in the calm
- **WHEN** fog is warned, holds and ends
- **THEN** the grey is half closed half way through the warning, closed to 8 tiles while it holds, half open 4 s before its end and gone after it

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

### Requirement: What the weather is good for
As a squall starts, each peer's own player ashore SHALL say one line by what is on the island, but for a captive, who only names the weather, and one who died, who says nothing ("Who speaks of the weather"). While the guard has people ashore it is that they are still there ("The rain hides a launch once the guard has left"); otherwise: with a raft on the beach that may leave (one at 30 or more) and a patrol, that the patrol does not go out and now is the time to leave, with its cost; with a patrol and no raft, or one too loose to leave, that fires go out and the patrol is in port; with no patrol, that no fire will last. As the trade wind starts, a player whose raft has a sail and may leave SHALL say that now is the time where the island offers a way out on the raft that needs that wind, unless a launch there must wait for the dark, and not to a player who could ride the Gulf Stream (escape-routes "Ride the Gulf Stream"), whose crossing is shorter and whose place a breeze takes. With no sail, or where no way out needs the wind, nothing is said: the sail pulls the same in any weather. At sea neither is said. It is drawing only and changes nothing in the simulation. With exactly 1 player, offline, it SHALL be the same.

#### Scenario: Solo, a raft and a patrol
- **WHEN** a squall starts on a patrolled island where a lone player has a raft on the beach
- **THEN** the player says the patrol does not go out in this rain and that it is now

#### Scenario: Solo, a raft too loose to leave
- **GIVEN** exactly one offline player on a patrolled island with their raft at 18 on the beach
- **WHEN** a squall starts
- **THEN** the player says that fires go out and the patrol is in port, and nothing of leaving

#### Scenario: No patrol
- **WHEN** a squall starts on an island with no patrol
- **THEN** the player says no fire will last, and nothing about a patrol

#### Scenario: A sail and nobody watching
- **WHEN** the trade wind starts on an island that offers the way out under sail, the raft has a sail and no patrol would see it leave
- **THEN** the player says that with the sail it is now

#### Scenario: A sail under the patrol's eyes
- **WHEN** the trade wind starts by day on a patrolled island
- **THEN** the player does not say to leave

#### Scenario: Solo, a wind that opens nothing
- **GIVEN** exactly one offline player on an island that offers no way out under sail, with a sail on the raft
- **WHEN** the trade wind starts
- **THEN** the player says nothing of leaving

#### Scenario: Solo, one who can ride the Stream
- **GIVEN** exactly one offline Maestro with a compass and charts, on the last bar, with a sail on the raft
- **WHEN** the trade wind starts
- **THEN** the player says nothing of leaving

### Requirement: The cave's tide is told
On an island whose cave has an inner chamber with its crevice not yet searched, each peer's own player SHALL say, once an island each, within 5 tiles of the crevice: at high tide, that the back is full of water and opens at low tide (not after the other line was said); at low tide, that it is dry and has a crack in the rock. A player standing in the chamber in the tide's warning time before the flood SHALL say once that tide that the water is coming in. A player the flood catches there SHALL say so on their own screen, with the name of what it took from their hand, if anything; the host tells a caught client. None of it changes what the tide does, takes or holds. With exactly 1 player, offline, it SHALL be the same and nothing is sent.

#### Scenario: Solo, first at high tide and then at low
- **WHEN** a lone player comes to the back of the cave at high tide and is there again at low tide
- **THEN** they say once that it is full of water, and once that it is dry

#### Scenario: The turn is near
- **WHEN** a player stands in the chamber 40 s before the flood
- **THEN** they say the water is coming in

#### Scenario: Caught with rope in hand
- **WHEN** the flood catches them and takes 1 rope
- **THEN** they say the tide caught them and that the sea took the rope

#### Scenario: A client is caught
- **WHEN** a client's player is in the chamber at the flood
- **THEN** that client's player says so, and the host's says nothing

#### Scenario: Searched already
- **WHEN** a player comes near a crevice somebody searched
- **THEN** nothing is said of it

### Requirement: Going on is not a restart
Going on with a kept run SHALL not be a restart of the island. A squall SHALL come when it was due: the pressure behind it is kept with the run. A hurricane warned or blowing SHALL keep the time it had left, and one that has passed SHALL not come again. A raft or a boat tied down against it SHALL still be tied, and a boat it took SHALL stay gone. The same holds with exactly 1 player, offline.

#### Scenario: A squall about to break
- **GIVEN** a solo player told that water is coming
- **WHEN** they close the game and go on
- **THEN** the squall comes after the same wait

#### Scenario: Five seconds left
- **GIVEN** a solo player on the storm key 5 s before the hurricane comes in
- **WHEN** they close the game and go on
- **THEN** it comes in within 5 s

#### Scenario: Already passed
- **GIVEN** a solo player who lived through the hurricane
- **WHEN** they close the game and go on
- **THEN** no hurricane is warned and the sea is open

#### Scenario: Tied down
- **GIVEN** a solo player on the storm key who tied the raft down, with less left of the warning than the ties stay open
- **WHEN** they close the game and go on
- **THEN** the raft is still tied and stands when the hurricane comes in
- **AND** the ropes it took are neither given back nor asked for again

#### Scenario: The family's boat
- **GIVEN** a solo player on the storm key who tied the family's boat down, or left it loose when the hurricane came in
- **WHEN** they close the game, during the storm or after it, and go on
- **THEN** the tied boat is still tied and carries them once the storm has passed, and the lost one is still gone

### Requirement: Rain with the sun out
When a squall's first drops are drawn while the noon sun is still out, a peer's own player who stands in it, in the open, SHALL say one of the data's handwritten lines, once a run, in turn after whatever they are saying: that the sun burns as before. It SHALL be the one they have not heard, or heard longest ago. In the shade, in the water, outside 10:00 to 16:00, under the grey sky of a norte, under a screen or before a hurricane nothing is said. No meter changes. With exactly 1 player, offline, the one player says it.

#### Scenario: Solo, drops at noon
- **GIVEN** one offline player in the open at 11:00 with a squall 40 s away
- **WHEN** it is 29 s away and the first drops fall
- **THEN** they say one of the lines, and nothing more of it for the rest of the run

#### Scenario: Solo under a roof
- **GIVEN** one offline player in the shade at noon
- **WHEN** the first drops fall
- **THEN** they say nothing of the sun

#### Scenario: Solo, a hurricane's first drops
- **GIVEN** one offline player in the open at noon on the storm key
- **WHEN** the hurricane is 8 s away and its first drops fall
- **THEN** they say nothing of the sun, and a later squall still gets its line

#### Scenario: Solo under a norte
- **GIVEN** one offline player in the open at noon while a norte has the sky grey
- **WHEN** the first drops fall
- **THEN** they say nothing of the sun

### Requirement: The first picture is as dark as its hour
The first picture a player sees of a run SHALL be as dark as the clock and the sky say, with no change of its own before or after. Only what changes afterwards SHALL come little by little. The same with exactly 1 player, offline.

#### Scenario: Solo at dawn
- **GIVEN** exactly one player offline whose run begins at dawn
- **WHEN** the island is first drawn
- **THEN** it is as dark as that hour asks for, and from there it only clears

### Requirement: The norte closes the sky at night
When the norte's level that greys the sky comes at night, the player SHALL say it in words of the night (no stars or moon, and no water from the still tomorrow), and never that the sun has gone. It SHALL have at least three ways in Spanish and in English, chosen like those of any other news. By day, and for the other levels, the usual lines are said. The same with exactly 1 player, offline.

#### Scenario: Solo, at midnight
- **GIVEN** exactly 1 offline player on a reef, at night, with the norte at level 1
- **WHEN** level 2 comes
- **THEN** the player speaks of the stars or the moon, and says that the still gives no water tomorrow

#### Scenario: Solo, at noon
- **GIVEN** the same player by day
- **WHEN** level 2 comes
- **THEN** one of the usual lines is said

### Requirement: A hollow with no cave is told as one
Where the tide's inner chamber lies beside a roof and not a cave (the coast cay's guard post, its fishing village, the lighthouse keeper's house), what each player says of it at high and at low tide SHALL speak of a hollow in the rocks and never of a cave. On the islands with a cave (the reef, El Loco's key) it stays the cave's. When it is said, how often and to whom are as "The cave's tide is told" has them. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, in the fishing village
- **GIVEN** 1 player, offline, 1 tile from the crevice by the village's houses
- **WHEN** the tide is high, and then low
- **THEN** they say that a hollow in the rocks is full of water, and then that it dried and has a crack at the bottom

#### Scenario: Solo, on the reef
- **GIVEN** 1 player, offline, 1 tile from the crevice by the reef's cave
- **WHEN** the tide is high, and then low
- **THEN** they say it of the back of the cave

### Requirement: A squall over a norte
The lines of the squall's forecast that speak of a still or a blue sky (`still_air`) SHALL NOT be said while a norte blows, and those written for a norte (`in_norte`) only then; each kind has at least one line left at any time. The rest take turns as before. Solo the same.

#### Scenario: Solo, rain on top of the wind
- **GIVEN** exactly one player, offline, on a reef where the norte already blows
- **WHEN** a squall is forecast
- **THEN** what they say does not praise the calm, and with the norte's own line the wind is named

### Requirement: The rain hides a launch once the guard has left
A weather that keeps the patrol in port SHALL say so to each player who may launch (`launch_line`) only when no boat has its people on the island or rowing in or out. While one has, that player SHALL be told so instead (`guard_ashore_line`), once, and the other line when they have gone if the weather still holds. Solo the same.

#### Scenario: Solo, a squad in the rain
- **GIVEN** exactly one player, offline, with a finished raft and a squad ashore as a squall begins
- **WHEN** the squall falls, and later the squad has rowed off with the rain still falling
- **THEN** they read first that the guards are still there, and then that nobody will see them go

### Requirement: No clouds on their way under a downpour
The lines of the norte that tell of its clouds SHALL wait while it rains and be said once the rain has stopped, for the level that holds then. The line of the last level, which names no clouds, SHALL NOT wait for it. What still waits when the player leaves the island SHALL go unsaid. Solo, offline, the same.

#### Scenario: Solo, a squall over the first clouds
- **GIVEN** exactly one player, offline, under a squall when the norte's first level is reached
- **WHEN** the rain stops
- **THEN** they tell of the clouds then

#### Scenario: Solo, gone before the rain stops
- **GIVEN** the same player, who sets off under the squall
- **WHEN** the rain stops at sea
- **THEN** nothing is said of the norte's clouds

### Requirement: The guards in the rain send nobody back
What the player says of a squall while the patrol's people are on the island SHALL give no order to wait for them, for the goal may say to set off. The hint of a route that needs the breeze SHALL say to leave while it blows, and never to wait for it, since it is read as the breeze starts. Solo, offline, the same.

#### Scenario: Solo, the goal says to go
- **GIVEN** exactly one player, offline, on a beach with a guard squad ashore and a squall starting
- **WHEN** they say so
- **THEN** no way of the line tells them to let the guards leave first

### Requirement: The calm before the hurricane
When the host warns the hurricane at the party's landing, whatever weather was running SHALL end there and give way to calm, on every peer, with nothing laid again on the island for its end. This is the one case in which a squall ends before its time and no trade wind follows it: the exception to "Weather states", "Calm and squall data" and "Trade wind after the squall". The warning keeps its whole time. A warning or a storm that a saved run comes back with is left as it was. Solo, offline, the same.

#### Scenario: Solo lands in a squall
- **GIVEN** one offline player who reaches the storm key under a squall
- **WHEN** they land
- **THEN** the rain stops, no bolt falls until the storm's own, 30 s before it, and the hurricane comes in 150 s after the landing

### Requirement: Who speaks of the weather
As a weather starts, the words over a player's head about what it is good for SHALL be said only by whoever can use them: a captive SHALL say what the weather is and nothing of leaving or hiding (of a fog, whose words are about hiding, nothing), and a player who died SHALL say nothing. The weather's window shows its name to all. Each peer says it for its own player. Solo, offline, the same.

#### Scenario: Solo, in the guards' hands
- **GIVEN** exactly one player, offline and captive, on an island with a patrol boat
- **WHEN** a squall starts
- **THEN** their words name the rain, and not that the boat is in port

#### Scenario: Watching from beyond
- **GIVEN** a player who died and watches a friend
- **WHEN** a squall starts
- **THEN** no bubble of theirs shows, and the window reads its name

### Requirement: What the storm leaves is uncovered
What the hurricane leaves on ground its surge covers SHALL be laid as the water leaves that ground, ring by ring, and drawn on each screen, and offered to that screen's own player, once the water's edge has passed it. What it leaves farther in SHALL be laid from the surge's first fall on, each find as soon as no player has its place in view (a crab from where it walks), and at the latest as the storm passes, when one that is still in view is seen dropped there by the last gust. Nothing is laid twice for one storm, also where a player has taken it before the storm is over. What the island lays while the surge stands over its place (a run gone on with, a friend who joins) SHALL be drawn and offered in the same way, once the water's edge has passed it, and never on the standing sea. While the sea is drawn over a find nothing tells of it: a pointed mark does not name it, no sign or palm opens round it, no crab lifts it and no nudge of the dead moves it: they reach only what the host has out of the water. What a player sets down, lays from their hands or lets fall where the water's edge still is SHALL be seen at once, and so SHALL every pick-up of an island they land on next. The same with exactly 1 player, offline.

#### Scenario: Solo on the beach as the sea goes down
- **GIVEN** one offline player in sight of a beach whose driftwood they had taken
- **WHEN** the surge's last ring runs back into the sea
- **THEN** the driftwood that comes back there is first seen as the water's edge passes it, and no prompt names it before

#### Scenario: Solo in the house
- **GIVEN** one offline player under the family's roof, who had taken the dry grass beyond their view
- **WHEN** the surge has begun to fall
- **THEN** the grass is there again before the storm is over, and nobody saw it come

#### Scenario: Taken before the storm is over
- **GIVEN** one offline player who takes a piece of driftwood that the falling sea has just uncovered
- **WHEN** the storm passes
- **THEN** no second one is laid there

#### Scenario: Solo goes on in mid-storm
- **GIVEN** one offline player who put the run away with the surge at its third ring
- **WHEN** they go on with it
- **THEN** nothing is seen lying on the flooded beach, and what lies there is seen ring by ring as the sea leaves it

#### Scenario: A friend joins in mid-storm
- **GIVEN** a host on the storm key with the surge at its third ring
- **WHEN** a friend joins and their share of the island is laid
- **THEN** neither screen shows any of it lying on the sea

#### Scenario: Solo lays a torch on wet sand
- **GIVEN** one offline player on sand that the surge has just left, with the water's edge still drawn over it
- **WHEN** they lay a torch or a snare there
- **THEN** it is seen going down from their hands, and they can take it up again

#### Scenario: Solo, a find still under the sea
- **GIVEN** one offline player on the beach as the surge goes down, and driftwood laid where the sea is still drawn
- **WHEN** they stand by a sign that it lies behind
- **THEN** the sign stays whole, and opens round the driftwood once the water has run off it

#### Scenario: A friend walks as a crab
- **GIVEN** a friend who has died and walks as a crab 14 tiles from the last of the living
- **WHEN** the surge falls and the storm lays its finds
- **THEN** no find farther in than the surge comes out of nothing on the ground that the friend has in view: it is laid while they look elsewhere, or is seen dropped there by the last gust; what lies on the beach comes out from under the sea as its edge passes it, in their view too

#### Scenario: One who has died reaches for a thing in the sea
- **GIVEN** a player who has died with a friend still alive, and walks as a crab beside a rope that the surge has covered and the host has not taken yet
- **WHEN** they press to lift it, or nudge it as an ánima
- **THEN** nothing comes out of the water, and a rope that lies dry beside it can be lifted and nudged as before
