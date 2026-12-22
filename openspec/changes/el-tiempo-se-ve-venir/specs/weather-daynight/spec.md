## MODIFIED Requirements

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
In the dark phases of `light_tuning.tres` (the night) each peer's screen SHALL be darkened by `darkness` (0.8) everywhere except within `night_sight_tiles` (2.5) of that peer's own living player and within the pool of each lit fire (its company radius) and each lit light (lamp, torch, raft lamp, flare), with the dark coming on over `edge_tiles` in `edge_steps` hard steps. The dark comes down slowly, by the clock alone: a `dusk_share` of it over the last `dusk_s` seconds of the phase before, all of it by `close_s` seconds into the night, and it opens again over the first `open_s` seconds after it, never faster than `fade_s` for the whole of it. While it closes the player's own circle closes too, from `dusk_sight_tiles` to `night_sight_tiles`. It is drawing only: the host never asks what a player could see, HUD layers are not darkened, and nothing a player may do changes. A lone player's screen follows the same rule.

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
