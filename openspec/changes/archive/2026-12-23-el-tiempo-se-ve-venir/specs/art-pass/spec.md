## ADDED Requirements

### Requirement: The weather's colour comes on in seconds
When the weather changes, or a norte's clouds close over, the screen's tint SHALL go from the old weather's colour to the new one's over the weather data's `tint_ease_s` and end on it exactly; in no thirtieth of a second does its luminance change by more than 0.05. The sky's own tint (`WorldSky.tint()`) changes at once, as before, and it is what every rule and every peer reads; only the drawing eases, and what is drawn to match the screen (a fire's pool, a lamp, a lit window) follows the drawing. While a fade covers the screen the colour is the sky's at once. With exactly 1 player, offline, the same.

#### Scenario: A solo squall darkens the screen
- **GIVEN** one offline player at noon in calm weather
- **WHEN** a squall starts, runs and ends
- **THEN** the screen darkens over its `tint_ease_s` to exactly the squall's tint, and lightens as slowly back to calm's

#### Scenario: No rule waits for the screen
- **GIVEN** a hurricane that has just started
- **WHEN** the sky's tint is read in that same frame
- **THEN** it is already the hurricane's, while the screen is still on its way

#### Scenario: An island reached under a norte
- **GIVEN** one offline player who sails to an island whose norte is at the cloud level
- **WHEN** the fade clears
- **THEN** the sky is grey from the first frame

### Requirement: A storm's gusts are seen
While a squall or a hurricane blows, its wind SHALL come in gusts: a front that crosses the island from east to west every few seconds, whose strength at a place and a moment is a pure function of the day clock and the place, so every peer sees the same gust with nothing sent. In a gust the rain thickens, a pale sheet with a leaning ragged edge goes by, wind streaks fly in bunches, the palms bend further, and leaves, sheaths and fronds are torn off land where something grows, never off the sea. Between gusts a streak or two fly alone. `StormOverlay.gust_rose` tells a gust's arrival over the viewer once. The rain keeps to its share of the view. Drawing only.

#### Scenario: One gust for everything
- **GIVEN** one offline player on an island with palms in a squall
- **WHEN** a gust crosses the view
- **THEN** the thick rain, the bunch of streaks and the palms' deepest lean go west together

#### Scenario: Nothing flies off the sea
- **GIVEN** one offline player on a raft crossing in a squall
- **WHEN** gusts cross the view
- **THEN** the rain and the streaks show them, and no leaf flies

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on, in a hurricane
- **WHEN** the storm is drawn
- **THEN** no streak, no sheet and nothing torn off is drawn, the palms lean without swaying, and the rain falls as before

### Requirement: The hurricane is seen coming
Through a hurricane's warning every screen SHALL show a build-up of its own, from `hurricane_ramp.tres` and the sky state every peer already has: a green veil that deepens in whole steps, a sea that goes slack, and no wind, no rain and no moving palm, until its last `arrive_s` seconds; then the cloud's edge crosses, the light rain and the first wind come, and the palms begin to bend. While it blows its rain SHALL be its own overlay, faster, thicker and flatter than the squall's, with longer streaks, closer gusts and more torn off the land. After it the veil and a light rain step back out as after a squall. The horizon's line, the countdown and what the player says are unchanged. Drawing only.

#### Scenario: Dread, arrival and blow
- **GIVEN** one offline player on the storm key in a clear sky
- **WHEN** the hurricane is warned, then nearly due, then falls
- **THEN** the sky greens in steps over a slack sea with not a palm moving, then the first rain and wind come in its last seconds, then rain flies almost flat and the palms bend further than in any squall

#### Scenario: Two storms, two looks
- **GIVEN** the shipped data
- **WHEN** the squall's rain and the hurricane's are compared
- **THEN** every plane of the hurricane's goes further to the side for each row it falls than the squall's

### Requirement: Rain lands on what is under it
Each drop's splash SHALL be drawn as its cell takes it: a crown on open ground, a ring on water, a hard bounce on a roof. Inside a gust there are half as many again.

#### Scenario: Shore, sea and roof
- **GIVEN** one offline player by a roofed hut on the shore in a squall
- **WHEN** the rain falls over the view
- **THEN** crowns show on the sand, rings on the sea and bounces on the roof

### Requirement: Thunder far off lights the sky
When the thunder of a storm rolls and no bolt of this island's or this crossing's lightning is due, the screen SHALL light faintly from the top in two short pulses, less while the storm is only coming, never more than two in a second. `StormOverlay.sky_flickered` tells it. Not with "Reducir destellos" on. Drawing only.

#### Scenario: A squall's thunder
- **GIVEN** one offline player in a squall
- **WHEN** the thunder plays
- **THEN** the sky lights twice, faintly, and is as before within a quarter of a second

#### Scenario: Reduced flashes
- **GIVEN** the same with "Reducir destellos" on
- **WHEN** the thunder plays
- **THEN** the light of the screen does not change

## MODIFIED Requirements

### Requirement: Squall on screen
While a weather whose data names an overlay runs, every peer SHALL draw it over the world view, under the name tags and inside the sky's tint. The squall's overlay is rain: thin diagonal streaks in light palette colours in more than one plane, the far ones short, grey and slower, the near ones long, pale and faster, each sliding down its own slant at 200 px a second or more, and covering together at most a quarter of the view, light then heavy. It comes on over about a second and a half and, when the weather ends, thins out over two and a half before it goes. Where a drop lands, a splash is drawn, placed by a hash, never by chance. A weather's pace data speeds the foam, easing in and out so it never jumps. All of it only draws. A solo player sees the same squall.

#### Scenario: A solo squall
- **GIVEN** one offline player on the sandbar in calm weather
- **WHEN** a squall starts, and 120 s later ends
- **THEN** while it runs a rain overlay is shown inside the tinted world, and the sea's and the foam's pace rise to the squall's; once it ends the rain thins out and is gone within three seconds, and both paces ease back to calm's

#### Scenario: Rain stays thin
- **GIVEN** the rain's tiles, light and heavy, a gust's plane with them
- **WHEN** their opaque pixels are counted
- **THEN** the light planes cover at most 12% of the view and all the planes together at most 25%, every pixel a master palette colour, fully opaque or fully transparent

#### Scenario: The foam speeds up without a jump
- **GIVEN** the island's foam clock in calm weather
- **WHEN** a squall starts and every frame is stepped at 60 frames per second
- **THEN** the foam's clock never advances more than the squall's pace times the frame time in one step, and at the end of the ease it advances at the squall's pace

#### Scenario: Rain on the crossing
- **GIVEN** one offline player on a raft crossing when a squall starts
- **WHEN** the crossing is drawn
- **THEN** the rain overlay covers the crossing's view inside the tint, and the crossing's sea runs at the squall's pace

### Requirement: The squall builds on screen
Every scene that tints its world SHALL show the squall's build-up, drawn under the tint from the sky state every peer already has: nothing in a clear sky; a thin blue-grey veil and a few wind streaks while a squall is forecast; through the warning the veil and the wind growing in the tuning's whole steps, never falling back, each step crossing the view from the east as the lobed edge of a cloud's shadow, with a light rain near its end; while the squall falls its own tint and rain, the veil and the light rain giving way as those come on, with the wind at its most; and after it ends, on a screen that saw it fall, the veil and a light rain stepping back out to nothing over the tuning's time. A screen that did not see the squall fall, and a warning that comes to nothing, show no passing. Every number is in `storm_ramp.tres`. It only draws: the sky, its tint and the simulation are never changed, and nothing is sent. One offline player sees all of it.

#### Scenario: Build, blow and back out
- **GIVEN** one offline player's screen in a clear sky
- **WHEN** a squall is forecast, then warned, then nearly due, then falls, then ends
- **THEN** the overlay is nothing, then a thin veil with wind and no rain, then a darker veil, then darker still with a light rain, then no veil once the squall's own tint and rain are on, then a lingering veil and light rain that are gone after the passing time

#### Scenario: Whole steps
- **GIVEN** the shipped tuning
- **WHEN** the warning runs from start to end
- **THEN** the strength takes exactly the tuning's number of values, each higher than the last

#### Scenario: The sky is untouched
- **GIVEN** the overlay stepped through a whole squall
- **WHEN** the sky's state and tint are read
- **THEN** they are what the weather alone made them

### Requirement: Palms lean in the trade wind
While the sky's current or warned weather tells `PALMS_LEAN`, every palm SHALL be drawn with its crown leaning downwind about its trunk base (the weather's `wind_push`, else its `unsteered_drift`, else east), easing in from the weather's start and out over its end and swaying a little around the lean. Its coconuts and nest SHALL lean with it, and a perched gull SHALL stay on its nest. A storm with a ramp (`StormRampTuning`: the squall, the hurricane) bends them the other way, west, as its rain falls: from its warning on, more as it falls, most of all as a gust goes by, with a short swing back after it; a trade wind that a storm interrupts dies down first. In any other weather a palm stands upright. A palm whose coconut is about to drop shakes. Drawing only; the same with exactly 1 player, offline.

#### Scenario: The brisa leans the palms east
- **GIVEN** one offline player on an island with palms, in calm weather
- **WHEN** the trade wind starts and blows for a few seconds
- **THEN** every palm's crown leans east by about the tuning's lean, its coconuts and nest with it, and its trunk base has not moved

#### Scenario: Upright again in calm
- **GIVEN** palms leaning in the trade wind
- **WHEN** the trade wind ends and calm follows
- **THEN** every palm stands upright

#### Scenario: Still air
- **GIVEN** an island in calm weather
- **WHEN** its palms are drawn
- **THEN** no palm leans

#### Scenario: A gull on a leaning palm
- **GIVEN** a gull perched on a nest palm
- **WHEN** the palm leans in the trade wind
- **THEN** the gull's feet stay on the palm's nest point and its synced position does not move

#### Scenario: No sway with reduced flashes
- **GIVEN** "Reducir destellos" on and the trade wind or a storm blowing
- **WHEN** a palm is drawn at different moments
- **THEN** it leans by the same amount each time

#### Scenario: A squall bends them west
- **GIVEN** one offline player on an island with palms, in a squall
- **WHEN** a gust crosses the island
- **THEN** every palm leans west, further while the gust is on it, and a palm in the east bends before one in the west

#### Scenario: A coconut shakes its palm
- **GIVEN** a palm with ripe coconuts in a storm's wind
- **WHEN** a coconut's drop is told
- **THEN** the palm's crown shakes for a quarter of a second and is still again

### Requirement: Lightning on screen
Each peer SHALL draw a marked strike as a crackle on the ground at its spot for the whole tell: crooked sparks on a ring that closes on the spot in three stages, more of them each time, over a lit patch that grows, and at the end sparks that climb from the spot. A fallen one SHALL be drawn as a jagged bolt from the top of the view down to the spot for a fifth of a second: a thick forked stroke, a dark gap, a thin second stroke, with a burst and a ring where it lands. After it a broken glow hangs for a quarter of a second, and on dry land the ground is left burnt for the tuning's `scorch_s`, with embers and two puffs of smoke at first; in the water and at sea nothing is burnt. The sparks, the jags, the forks and the burnt spot come from the strike, so every peer draws the same. The mark and the bolt are seen through the dark of the storm and the night. Drawing only.

#### Scenario: Marked and fallen
- **GIVEN** one offline player out in the hurricane
- **WHEN** a strike is marked at their feet and falls 1.5 s later
- **THEN** the crackle is drawn at their feet until the bolt falls, the bolt is drawn for 0.2 s, its glow is gone within half a second, and a burnt spot stays on the sand and wears away

#### Scenario: The same bolt everywhere
- **GIVEN** a host and a client watching the same strike fall
- **WHEN** each draws the bolt
- **THEN** both draw the same jags, and the same burnt spot in the same place, with nothing sent for it

#### Scenario: The mark closes in
- **GIVEN** a marked strike
- **WHEN** its tell runs from start to end
- **THEN** its sparks are 3, then 5, then 7, on a ring that narrows, and in the last third some climb from the spot

#### Scenario: Still with reduced flashes
- **GIVEN** "Reducir destellos" on and one offline player
- **WHEN** a strike is marked and falls
- **THEN** the mark is one steady ring that closes on the spot, the bolt is one steady pale stroke for a fifth of a second, and the ground is left burnt as before

### Requirement: The flash and the thunder
When a bolt falls, each peer SHALL flash its whole screen white, from the same frame the bolt is first drawn in, for a tenth of a second, fading out, and play the thunder crack at once, loud within the view and softer away from it. With "Reducir destellos" on, no full-screen white is drawn: the bolt and the crackle still are. Sound and drawing only: neither changes the simulation.

#### Scenario: Flash and crack
- **GIVEN** one offline player watching a bolt fall on screen
- **WHEN** it falls
- **THEN** the screen flashes white and fades within 0.1 s, and the thunder plays

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** a bolt falls on screen
- **THEN** no full-screen white is drawn, the bolt is drawn and the thunder plays

### Requirement: Scrolling sea
Water cells SHALL show one moving sea under the land layers: a seamless water texture drifting at a steady speed, with shallows drawn a palette step lighter than deep water and brackish water in a step of its own, every colour on the master palette. A weather's presentation data may change that speed, and may name one for while it is only warned (the hurricane's sea goes slack before it); the change eases in and out, so the water never jumps. The steps SHALL meet in a curved line that does not follow the cell squares, and each water cell's centre is drawn in its own step while the line is at rest. The sea's motion comes from its own clock, which keeps running under a solo pause, and never from simulation state; only the current or the warned weather's pace sets how fast that clock runs.

#### Scenario: Shallows read lighter than deep water
- **GIVEN** a shallows cell beside a deep cell
- **WHEN** the sea is drawn
- **THEN** the shallows cell's colours are the lighter step and the deep cell's the darker one, both from the master palette

#### Scenario: The sea moves on its own
- **GIVEN** a solo game on the sandbar with the player standing still
- **WHEN** two frames are drawn a second apart
- **THEN** the water texture has moved and no cell has changed its terrain

#### Scenario: The deep edge is soft and every cell keeps its step
- **GIVEN** the sandbar and the coast cay built for one offline player
- **WHEN** the sea's depth mask is read at each water cell's centre, with the line at rest
- **THEN** every deep, shallows and brackish cell's centre shows its own step
- **AND** between a deep cell and a shallows cell beside it the mask is graded, not a step at the cell border, so the line rounds the corners of the coast instead of copying them

#### Scenario: A squall speeds the sea without a jump
- **GIVEN** a solo game on the sandbar in calm weather, its sea clock running at pace 1
- **WHEN** a squall starts and the sea is stepped every frame
- **THEN** the sea clock's pace rises to the squall's sea pace over the ease time, and in no frame does the clock advance more than that pace times the frame time

#### Scenario: The sea keeps moving under a solo pause
- **GIVEN** one offline player on the sandbar who pauses the game
- **WHEN** a second passes while paused
- **THEN** the sea's and the foam's clocks have advanced, and the day clock has not

### Requirement: Reduced flashes cover every blink
With "Reducir destellos" on, no light, mark or creature SHALL flash or blink: a struck creature shows its spark without turning white, a bolt and its crackle keep one steady colour, thunder far off does not light the sky, and the marks that blink to warn (a creature's windup, a swarm, the cutter's lamp and siren, the drone's light, a patrol chip, the arrow of a talk card) stay lit instead. Every warning still shows, for 1 player as for four.

#### Scenario: The cutter gives chase
- **GIVEN** "Reducir destellos" on
- **WHEN** the coast guard cutter chases the raft
- **THEN** its siren is drawn lit without blinking

#### Scenario: A blow
- **GIVEN** "Reducir destellos" on and 1 player
- **WHEN** they hit a crab
- **THEN** the spark shows and the crab does not turn white
