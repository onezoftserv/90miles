# audio Specification

## Purpose

TBD - created by archiving change danger-music. Update Purpose after archive.

## Requirements

### Requirement: A real threat starts the danger stem
Each peer SHALL work out, from state the host already syncs, whether a real threat is engaged on its own player, and SHALL ask the audio service for the danger stem at its level while its danger state is on, eased as "A danger that is far eases" says, and at 0 while it is off. The danger stem is whichever of the danger's tunes has the turn ("The danger has two tunes"), or the hunt while all there is to fear is people who look ("People who look are heard on tiptoe"). A threat is: a creature in a state the tuning lists as near, within the tuning's reach of the player; a creature in a state the tuning lists as island-wide, anywhere, while the player is not riding a crossing; on the crossing the player rides, a warned shark fin that was neither shooed nor killed, until the tuning's linger after its strike time (the tiger counts as shooed once she turns because the small shark that stood for her was killed); or, there too, a creature within that reach that has bitten and waits to bite again (the tuning's `water_states`), while any rider is in the water. A warning (a raid gathered at its nest, a patrol boat on its lap or on the horizon, a dinghy rowing in) SHALL NOT be a threat. A player who watches a teammate hears that teammate's danger ("Whoever watches hears"), and a crab the beach's ("A crab has the music of the beach"); one who is dead with nobody to watch, or has no body, hears none. This SHALL work the same with exactly one player, offline.

#### Scenario: A patrol alert, solo
- **GIVEN** one offline player on an island whose patrol boat goes on alert
- **WHEN** the alert has lasted the enter delay
- **THEN** the danger stem is asked for at its level: the hunt if the boat searches, a tune of the danger if its light is on the player

#### Scenario: A chase out of reach
- **GIVEN** a crab chasing someone more than the engage reach from this peer's player
- **WHEN** the peer reads its state
- **THEN** it is not a threat to this peer

#### Scenario: A fin beside the raft
- **GIVEN** a rider on a crossing whose shark pass was warned
- **WHEN** the fin was not shooed and its strike is not more than the linger behind
- **THEN** it is a threat; a shooed fin is not

#### Scenario: Solo, in the water with a hammerhead
- **GIVEN** one offline player who fell in from a raft that a hammerhead follows
- **WHEN** it bites, swims off for its eight seconds, and comes back to bite again
- **THEN** the danger's tune plays from its first stalk without a stop; and once the player is back aboard it is asked down to 0 `sea_calm_after_s` later

#### Scenario: Solo, a shark killed before its pass
- **GIVEN** one offline player on a crossing whose shark was warned, and the danger's tune that it brought
- **WHEN** they kill it before it strikes
- **THEN** it is a threat no more, and the tune is asked down to 0 `sea_calm_after_s` later

### Requirement: The danger state holds
The danger state SHALL start only after a threat has lasted the tuning's enter delay, SHALL last at least the tuning's minimum, and SHALL end only after no threat has been read for the tuning's quiet wait; a threat that returns during the wait starts the wait again. After it ends, a new danger SHALL NOT start before the tuning's minimum calm. A near threat that started a danger SHALL keep it out to the tuning's wider reach. On a crossing the danger SHALL end once no threat has been read for the tuning's `sea_calm_after_s`, however short it was: a fin that has gone does not come back round a bush. But a danger that plays SHALL go on while the next shark pass of the crossing's plan will be warned within the tuning's `sea_next_fin_s`, for the tune would hardly be back; and no danger SHALL start before there is a fin. As a crossing begins or ends it SHALL end at once ("What was after them stays behind").

#### Scenario: The threat ends
- **GIVEN** a danger on an island that has played longer than its minimum
- **WHEN** no threat is read for less than the quiet wait
- **THEN** the stem is still asked for; once the wait has passed it is asked down to 0

#### Scenario: Stepping across the edge
- **GIVEN** a danger started by a creature inside the engage reach
- **WHEN** the creature is beyond the engage reach but inside the wider reach
- **THEN** it is still a threat

#### Scenario: Solo, a fin that has gone
- **GIVEN** one offline player on a crossing whose shark is a threat for six seconds
- **WHEN** it is none any more
- **THEN** the danger's tune is asked down to 0 `sea_calm_after_s` later

#### Scenario: Solo, a fin shooed at once
- **GIVEN** one offline player who shoos a fin two seconds after it came
- **WHEN** `sea_calm_after_s` has passed
- **THEN** the danger's tune is asked down to 0, though it has not lasted the minimum that it has ashore

#### Scenario: Solo, two fins a breath apart
- **GIVEN** one offline player whose crossing has two shark passes 7.5 s apart
- **WHEN** they shoo the first
- **THEN** the danger's tune plays until `sea_calm_after_s` after the second is behind, without a stop between them

### Requirement: The patrol layer follows the boat in steps
Each peer SHALL ask for the patrol stem at a level set by the nearest patrol boat: growing over its horizon warning to the tuning's horizon level, by distance while it is in sight (full within the near distance, 0 at the far distance), and the tuning's squad level while its squad's dinghy is out. The level SHALL move in the tuning's number of equal steps and SHALL change step only when the raw level is more than the tuning's slack past the edge of the current step. When the last boat is out of reach the stem SHALL stay at its lowest step if a boat will be heard again within `patrol_hold_s`, on its lap or from over the horizon, and for no longer than that; if none will, it SHALL be asked down to 0 at once. A boat that a squall keeps in port, or that waits there after it for its turn to come out, SHALL hold no march, for nobody can tell when it comes. While the danger state is on the level SHALL be multiplied by the tuning's factor, which is 0: the danger's music and the patrol's are whole pieces and never sound together. A player riding a crossing SHALL hear none of the island's boats, held or not: the layer is then the cutter's ("The cutter has the march and leaves a sigh"), and 0 where there is none. A player who is dead with nobody to watch, or without a body, SHALL hear no patrol layer, held or not; whoever watches a teammate hears that teammate's ("Whoever watches hears"), and a crab the beach's ("A crab has the music of the beach").

#### Scenario: The boat comes in
- **GIVEN** a boat on its lap moving from beyond the far distance to on top of the player
- **WHEN** the peer reads it at several distances
- **THEN** the level asked for never falls, takes more than two values on the way and ends at 1

#### Scenario: A boat at an edge
- **GIVEN** a level that wobbles a little around the edge between two steps
- **WHEN** it is read many times
- **THEN** the step does not change

#### Scenario: The boat gives chase
- **GIVEN** one offline player who hears the patrol's march
- **WHEN** the danger state turns on
- **THEN** the danger stem is asked for at its level and the patrol stem at 0

#### Scenario: Solo, a boat that comes and goes
- **GIVEN** one offline player who hears the march of a boat
- **WHEN** its lap takes the boat out of reach for ten seconds and back
- **THEN** the march has not stopped

#### Scenario: Solo, a boat that is gone
- **GIVEN** one offline player who hears the march of a boat
- **WHEN** the boat is out of reach and its lap does not come near for half a minute
- **THEN** the patrol stem is asked down to 0 at once

#### Scenario: Solo, a squall sends the boat to port
- **GIVEN** one offline player who hears the march of a boat
- **WHEN** a squall sends it to port
- **THEN** the patrol stem is asked down to 0 at once

#### Scenario: Solo, pushing off
- **GIVEN** one offline player who hears a march that is held for a boat about to come back
- **WHEN** they board their vessel
- **THEN** the patrol stem is asked down to 0 at once, and so it is if they die

### Requirement: Music stems are set by level and a missing stem is silent
The audio service SHALL take a music stem's level (0 to 1) by id. A stem that is a loop of the sound bank plays and fades as loops do. A stem the bank does not list SHALL play nothing and raise no warning, and the request SHALL still be reported. Asking a stem never asked for to be at 0 does nothing.

#### Scenario: Music not made yet
- **GIVEN** a stem id the bank does not list
- **WHEN** it is asked for at 1
- **THEN** nothing plays, nothing is warned, and the request is reported

### Requirement: Music numbers are data
The stem ids and levels, the lists of threat states (each "<Behavior>.<STATE>"), the reaches, the hold times and the patrol layer's numbers SHALL live in `danger_music_tuning.tres`; adding a creature's state to the danger SHALL need no script change. The stems SHALL be rendered by the repository's music tool from their scores, loop, and be credited like the other sounds made here.

#### Scenario: A listed state that does not exist
- **GIVEN** the tuning file
- **WHEN** its lists are checked
- **THEN** every key names a behaviour and one of that behaviour's own state names

### Requirement: The music never changes the simulation
The danger state and the patrol layer SHALL read synced state only and SHALL write nothing to the session, its bodies, creatures or crossings, add no synced property or RPC and draw none of the game's random numbers. Which of its tunes a run begins with is this peer's own dice ("The danger has two tunes").

#### Scenario: Thirty seconds of danger
- **GIVEN** a solo run with a crab chasing and a boat on alert, both held still
- **WHEN** the music runs for 30 s
- **THEN** the boat's, the crab's and the player's state are unchanged, and the game's next random number is the one that it would have been

### Requirement: The surf comes from the shore
Each peer SHALL work out, from the island's terrain around its own player, how far the nearest sea tile is and to which side the sea lies, and SHALL ask the audio service for the surf loop at a level that is full within the tuning's near distance of the sea, falls as the distance grows and is 0 at the tuning's far distance or with no sea within the tuning's reach. The surf SHALL be heard from the side the sea lies on: to the right with the sea to the east, to the left with the sea to the west, centred when the sea lies equally to both sides. The night SHALL NOT lower the surf. On a ground with a share of its own (`surf_shares`: a hull, a buoy's deck) only that share of it SHALL be heard. This SHALL work the same with exactly one player, offline.

#### Scenario: Walking to the sea in the dark, solo
- **GIVEN** one offline player at night on a beach with the sea to the east
- **WHEN** the player walks east
- **THEN** the surf is asked for louder at each tile nearer the sea, and from the right

#### Scenario: The sea to the west
- **GIVEN** a player near a shore that lies to the west
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the left

#### Scenario: Deep inland
- **GIVEN** a player with no sea tile within the tuning's reach
- **WHEN** the peer reads the ground
- **THEN** the surf is asked down to 0

#### Scenario: The middle of a small cay
- **GIVEN** a player with the sea equally near on every side
- **WHEN** the peer reads the ground
- **THEN** the surf is heard from the centre

#### Scenario: Solo, inside the wreck
- **GIVEN** one offline player four tiles from the sea
- **WHEN** they stand on the wreck's plates in place of sand
- **THEN** the surf is asked for at less than half of what it was

### Requirement: Inland and lagoon beds follow the ground
Each peer SHALL ask for the inland loop at a level set by the share of growth terrain (the tuning's list) in the tiles around its player, full at the tuning's share and multiplied by the tuning's night factor during the night, and for the lagoon loop at a level set by the distance to the nearest still-water tile (the tuning's list), full within the near distance and 0 at the far distance. Still water SHALL NOT count as the shore.

#### Scenario: In the scrub
- **GIVEN** a player surrounded by growth by day
- **WHEN** the peer reads the ground
- **THEN** the inland loop is asked for at its level, and at night at that level times the night factor

#### Scenario: Beside the lagoon
- **GIVEN** a player two tiles from a brackish tile and far from the sea
- **WHEN** the peer reads the ground
- **THEN** the lagoon loop is asked for and the surf is not

### Requirement: Place beds stop off the island and never change the simulation
A player who rides a crossing, is dead with nobody to watch, or has no body SHALL hear none of the three place beds; whoever watches a teammate hears those of the place that teammate is in ("Whoever watches hears"), and a crab those of the beach it walks on ("A crab has the music of the beach"). The place beds SHALL read only the terrain and the tile listened from, SHALL write nothing to the session or its players, and SHALL add no synced property and no RPC.

#### Scenario: A dead player
- **GIVEN** a player near the sea who dies, with nobody else in the run to watch
- **WHEN** the peer reads its state
- **THEN** the three loops are asked down to 0

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the place beds and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame

### Requirement: A work radio by day
Each peer SHALL ask the audio service for the work radio's loop while, on that peer: the day phase is one the tuning lists (never the night); a tick of work landed within the tuning's camp reach of a camp thing (a fire, a bench, a build site or a raft) no longer ago than the tuning's linger; and its own player, or whoever they watch ("Whoever watches hears"), is alive, on the island and within the tuning's far distance of that camp thing, or they walk as a crab within that distance of it ("A crab has the music of the beach"). The level SHALL be full within the tuning's near distance and fall to 0 at its far distance. Otherwise the loop SHALL be asked down to 0. The loop SHALL be one made by the repository's own sound tool: no existing song, no station name and no voice. One player's work SHALL count, so this works with exactly one player, offline.

#### Scenario: Building at camp, solo
- **GIVEN** one offline player by day whose work lands a tick beside the bench
- **WHEN** the radio reads the tick
- **THEN** the loop is asked for at its level

#### Scenario: Work away from camp
- **GIVEN** a tick of work further than the camp reach from every camp thing
- **WHEN** the radio reads it
- **THEN** the loop stays at 0

#### Scenario: The work stops
- **GIVEN** the radio playing
- **WHEN** no camp work has landed for longer than the linger
- **THEN** the loop is asked down to 0

#### Scenario: Walking away
- **GIVEN** the radio playing for a player at the camp
- **WHEN** the player is beyond the far distance from it
- **THEN** the loop is asked down to 0 on that peer

### Requirement: The radio is silent at night and under threat
The work radio SHALL be asked down to 0 whatever the work while the day phase is not one the tuning lists, while the peer's danger state (danger-music) is on, and, when the tuning says so, while the peer's patrol layer is above 0. The tuning SHALL NOT be able to list the night phase.

#### Scenario: Night work
- **GIVEN** a player working at camp at night
- **WHEN** the radio reads the tick
- **THEN** the loop stays at 0

#### Scenario: A threat engages
- **GIVEN** the radio playing by day
- **WHEN** the danger state turns on
- **THEN** the loop is asked down to 0, and it is asked for again when the danger state turns off while the work goes on

### Requirement: The radio never changes the simulation
The work radio SHALL read only state the peer already holds, SHALL write nothing to the session or its players, SHALL add no synced property and no RPC, and SHALL NOT be heard by any creature, soldier or boat.

#### Scenario: Same run with and without it
- **GIVEN** the same solo run stepped twice with the same intents, once with the radio and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame

### Requirement: A noise with a sound is heard on every screen
The creature cues' tuning SHALL map noise sources to one-shot sounds of the standard bank (the botija's `botija` to `botija_note`, the conch horn's `conch_horn` to `guamo`). When such a noise is made on the host's world bus, the host SHALL tell every peer its place and source, once, and each peer, the host included, SHALL play the mapped sound placed from its own player as the world's cues are, and nothing beyond the hearing distance. Any other noise is told to nobody. Nothing in the simulation reads the message. A lone offline player hears their own, with no message sent.

#### Scenario: Solo hears their own note
- **GIVEN** one offline player who plays the botija at a lit fire
- **WHEN** the note's noise is made
- **THEN** `botija_note` is played once on their screen, at its bank level

#### Scenario: A client hears the host's note, and a far one does not
- **GIVEN** a host playing the botija, a client 3 tiles away and a second client beyond the hearing distance
- **WHEN** the note's noise is made
- **THEN** the first client plays `botija_note` once and the second plays nothing; a noise with an unmapped source reaches neither client

#### Scenario: Solo, the conch horn sounds
- **GIVEN** one offline player with a conch horn
- **WHEN** they blow it
- **THEN** `guamo` is played once on their screen

#### Scenario: A teammate hears the horn
- **GIVEN** a host who blows the conch horn, a client 6 tiles away and another 56 tiles away
- **WHEN** the noise is made
- **THEN** the first client plays `guamo` once and the second plays nothing

### Requirement: Sounds are data
Every sound the game plays SHALL be listed by id in one sound bank content file, with its audio file, bus (Efectos, Ambiente or Música), level, loop flag, random pitch spread and shortest repeat interval. The cue thresholds of the motor's swell and the thunder's interval SHALL live in the same file, and those of the body's warnings in `alarm_sounds.tres`. Every id SHALL resolve to a tracked audio file, and every loop's file SHALL loop. Adding, replacing or retuning a sound SHALL edit only content data and the credits, never a script.

#### Scenario: Every id resolves
- **WHEN** the verification checks run
- **THEN** each of the fifteen ids resolves to a tracked audio file that loads:
  - `sea`, `wind`, `night` and `patrol_motor` (loops);
  - `pickup`, `hurt_hit`, `hurt_big`, `hurt_drain` and `use_done`;
  - `thirst_low`, `raft_hit`, `loudhailer`, `thunder`, `arrival` and `compass_rattle`.
- **AND** the four loops load as looping streams and the rest do not

#### Scenario: Swapping a sound is a data change
- **WHEN** a designer replaces the `raft_hit` file with a CC0 recording
- **THEN** only the sound bank entry, the new file and the credits change, and no script is edited

#### Scenario: A missing file fails the checks
- **GIVEN** a bank entry whose file does not exist
- **WHEN** the verification checks run
- **THEN** they fail and name the id

### Requirement: Playing a one-shot by id
The audio service SHALL play a one-shot sound by its id at its bank level, with its pitch shifted at random within its spread and, for a tune written in C, by the key of the score heard most ("Short tunes are in the key of what plays"), and SHALL play repeated requests for one id inside its repeat interval once. An empty or unlisted id SHALL play nothing and SHALL NOT fail. The service SHALL report every sound it plays, so checks can read what was asked for without an audio device.

#### Scenario: Solo pinch plays the hit
- **GIVEN** a solo run, offline, with exactly 1 player at 100 health
- **WHEN** a land crab pinches the player for 5
- **THEN** `hurt_hit` is played once

#### Scenario: Unknown ids are silent
- **WHEN** something asks for the id `""` or `no_such_sound`
- **THEN** nothing plays and nothing fails

#### Scenario: A burst plays once
- **GIVEN** `pickup` with a repeat interval of 0.08 s
- **WHEN** it is asked for three times in the same frame
- **THEN** it plays once

### Requirement: Loops are set by level
The audio service SHALL set a loop to a level by its id. The loop starts when its level rises above silence, fades between levels over its bank fade time, and stops when set to silence, or waits there if the bank says that it keeps its place ("The march and the conga go on where they were").

#### Scenario: A loop fades in and out
- **GIVEN** the `night` loop is silent
- **WHEN** it is set to full, and later to silence
- **THEN** it rises to full over its fade time, then falls and stops

### Requirement: Own events are heard only by their player
A peer SHALL play these own-event cues for its own player only:
- `pickup`, `thirst_low` and `compass_rattle`;
- the hurt and use cues `hurt_hit`, `hurt_big`, `hurt_drain` and `use_done`, which follow the body whose meters the HUD shows (the teammate watched while dead).

Another player's own events SHALL NOT be heard. With exactly 1 player (solo, offline) the player hears all of their own events.

#### Scenario: A teammate's pick-up is not heard
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** Yuni picks up a coconut
- **THEN** Yuni's game plays `pickup` and Papo's does not

#### Scenario: A client's own hit
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a crab pinches Papo
- **THEN** Papo's game plays `hurt_hit` and Yuni's does not

### Requirement: Pick-up cue
`pickup` SHALL play when the player's bag gains an item, whether picked up or crafted, unless another sound tells that gain ("What another sound tells is not told again"). Taking items out, spending a use, and the first state a peer sees of a bag SHALL play nothing.

#### Scenario: Solo pick-up
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player picks up a piece of driftwood
- **THEN** `pickup` plays once

#### Scenario: Joining with a full bag is silent
- **GIVEN** a client rejoining a run with 4 items in their bag
- **WHEN** the host's state arrives
- **THEN** `pickup` does not play

### Requirement: Low-thirst cue
`thirst_low` SHALL play when the player's thirst falls to 25 or less, the step at which the Sed bar starts to pulse. It SHALL play again only after thirst has risen above 30 and fallen to 25 again. A player first seen at 25 or less is not warned until thirst has been above 30. It SHALL be one of the warnings of "Trouble is heard before it is read" and wait its turn with them, after the sun's and before hunger's. It SHALL be written as "Boca seca" ("Dry mouth") for whoever reads the sounds.

#### Scenario: Solo low thirst warns once
- **GIVEN** a solo player, offline, whose thirst is 26
- **WHEN** thirst falls to 25, then to 10
- **THEN** `thirst_low` plays once, with its words
- **AND** after a coconut raises thirst to 40, a later fall to 25 plays it again

#### Scenario: Solo, thirsty and hungry at once
- **GIVEN** one offline player
- **WHEN** their thirst and their hunger fall under 25 in the same moment
- **THEN** `thirst_low` is heard, and `hunger_low` `gap_s` later

### Requirement: Compass rattle cue
`compass_rattle` SHALL play when the broken compass's needle rattles on the player's HUD.

#### Scenario: Solo needle rattles
- **GIVEN** a solo player, offline, carrying the broken compass
- **WHEN** they come within the needle's first band of a concealed item
- **THEN** `compass_rattle` plays once

### Requirement: World events are heard by every peer
Each peer SHALL play the world-event cues from the run state it already holds, whatever player caused them: `sea`, `wind`, `night`, `thunder`, `patrol_motor`, `loudhailer`, `raft_hit` and `arrival`. With exactly 1 player (solo, offline) they play the same way.

#### Scenario: A client hears the host's squall
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a squall breaks on the host
- **THEN** both games play `thunder` and raise the `wind` loop

### Requirement: Ambience follows place, time and weather
- The `sea` loop SHALL play while a run is on screen, louder while the player rides a crossing.
- The `wind` loop SHALL play while the player rides a crossing and while a squall blows, louder in a squall, and softer under a roof ashore ("Under a roof the rain is further away").
- The `night` loop SHALL play during the night phase while the player is on an island.

#### Scenario: Solo night
- **GIVEN** a solo run, offline, on the first island
- **WHEN** the day phase turns to night
- **THEN** the `night` loop rises from silence and the `sea` loop keeps playing

#### Scenario: Solo crossing
- **GIVEN** a solo player on the first island by day
- **WHEN** they launch the raft and ride the crossing
- **THEN** the `sea` loop grows louder and the `wind` loop rises

### Requirement: Thunder
`thunder` SHALL play:
- quietly when a squall is warned;
- loudly when it breaks;
- again at random intervals from the bank while the squall lasts.

That randomness SHALL belong to the audio, never to the game.

#### Scenario: Solo squall
- **GIVEN** a solo run, offline
- **WHEN** a squall is warned and later breaks
- **THEN** `thunder` plays quietly at the warning and loudly at the break

### Requirement: Raft hit and arrival
- A hit SHALL be heard when the vessel the player rides in a crossing loses integrity to something other than its open leaks, told apart by what struck: `hit_palos` for floating sticks, `hit_rock` for a rock, `hit_big` for a squall or a waterspout, and `raft_hit` for anything else. A route whose vessel is not made of planks SHALL name its own sound, which takes the place of all but `hit_big` (a car's tin, a turtle's shell). The first value a peer sees of a vessel plays nothing.
- `arrival` SHALL play when the player's crossing ends with the player alive, and lower and softer when the current carried the vessel past its island. It SHALL NOT play for whoever lives to see the landing that ends the run ("A landing says one thing at a time").
- `ram_crunch` SHALL play under the loudhailer when the coast guard cutter rams the vessel.

#### Scenario: Solo raft hit
- **GIVEN** a solo player, offline, riding a raft in a crossing
- **WHEN** the raft strikes a rock and loses integrity
- **THEN** `hit_rock` plays once

#### Scenario: The same rock under a car
- **GIVEN** a solo player, offline, riding the almendrón
- **WHEN** it strikes a rock
- **THEN** `hit_metal` plays once

#### Scenario: Solo arrival
- **GIVEN** a solo player, offline, riding a crossing that is not the last
- **WHEN** the crossing ends with the player alive
- **THEN** `arrival` plays once

#### Scenario: Carried past
- **GIVEN** a solo player, offline, whose raft drifted past its overshoot line
- **WHEN** they land
- **THEN** `arrival` plays once, lower

### Requirement: The patrol motor swells over the horizon warning
While a patrol boat is in its horizon warning (the seconds before its lap, 20 s in the coast patrol's data), every peer whose player is on that island SHALL play the `patrol_motor` loop ("The patrol left behind is not heard at sea"). It swells from the bank's low level at the warning's start to its high level at the warning's end. This is the sound half of the Fable review's H5 warning; the horizon band's mark is unchanged. With exactly 1 player (solo, offline) the warning sounds the same.

#### Scenario: Solo warning swells
- **GIVEN** a solo run, offline, with the coast patrol's boat entering its 20 s horizon warning
- **WHEN** 5 s and then 15 s of the warning have passed
- **THEN** the `patrol_motor` loop is louder at 15 s than at 5 s
- **AND** it reaches the bank's high level as the warning ends

#### Scenario: A client hears the warning
- **GIVEN** a co-op run with Yuni hosting and Papo on a client
- **WHEN** a patrol boat is 10 s into its horizon warning
- **THEN** both games play the `patrol_motor` loop at about the same level

### Requirement: The patrol motor follows the boat in sight
While a patrol boat is in sight (on its lap, alerting, searching or chasing), the `patrol_motor` loop's level SHALL follow the boat's distance from the player's view: loudest within the bank's near distance, fading to its far level at the far distance. In the first `motor_settles_s` of a lap it SHALL be no lower than what goes from the warning's end down to its beginning, steadily in dB, so that the swell of a warning is never cut at its loudest. A boat that is away or docked SHALL be silent. With several boats, the loudest sets the level. On a crossing none of them does.

#### Scenario: The boat leaves
- **GIVEN** a solo run with a patrol boat whose lap ends
- **WHEN** the boat goes away
- **THEN** the `patrol_motor` loop fades to silence

#### Scenario: Solo, a lap that begins far off
- **GIVEN** one offline player, 80 tiles from where a patrol boat begins its lap
- **WHEN** its horizon warning ends, and then 3 s and then `motor_settles_s` of the lap have passed
- **THEN** the motor is at its loudest, then half way down in dB, and then silent

#### Scenario: Solo, a lap that begins near by
- **GIVEN** one offline player within the bank's near distance of the boat
- **WHEN** its lap begins
- **THEN** the motor stays at its loudest

### Requirement: Loudhailer
Each time a patrol boat calls out (each new loudhailer line shown over it), every peer whose player is on that island SHALL play one sound once ("The patrol left behind is not heard at sea"): `patrol_alert` at once while the boat is on alert, and `patrol_calm` for any other call, `one_moment_s` later. `patrol_calm` SHALL NOT play if by then any patrol boat of the island is on alert, searching or chasing, nor if an alert was called meanwhile, nor if this peer's player is told in that time that somebody was seen (`spotted_line`), and calls of several boats in that time SHALL be one. In place of `patrol_calm`, `rowed_off` SHALL play when the boat goes on its way with a player aboard, and `sea_shut` when the call is what ends a sea left open; during the scene of a capture that call plays nothing. The first state a peer sees of a boat plays nothing. The cutter of a crossing keeps `loudhailer`, which has takes that say other words, so that the lines of one pass do not all sound alike.

#### Scenario: Solo alert
- **GIVEN** a solo player, offline, spotted by a patrol boat's searchlight
- **WHEN** the boat calls out its alert
- **THEN** `patrol_alert` plays once

#### Scenario: Solo, all clear
- **GIVEN** a solo player, offline, on an island with one patrol boat that has given up its search
- **WHEN** it calls out that all is clear
- **THEN** `patrol_calm` plays once, `one_moment_s` later

#### Scenario: Solo, not so clear
- **GIVEN** a solo player, offline, and a boat that has just called out that all is clear
- **WHEN** it sees them 0.2 s later
- **THEN** `patrol_alert` plays, and `patrol_calm` does not

#### Scenario: Solo, all clear and a shout
- **GIVEN** a solo player, offline, and a boat that has just called out that all is clear
- **WHEN** they are told 0.2 s later that somebody was seen
- **THEN** `patrol_calm` does not play

#### Scenario: Solo, one gives up and another hunts
- **GIVEN** a solo player, offline, on an island with two boats, one of them chasing
- **WHEN** the other calls out that all is clear
- **THEN** nothing plays

### Requirement: Audio never changes the simulation
Sound SHALL be client-side output only. Choosing, playing, muting or failing to play a sound SHALL NOT change any simulated state: positions, meters, inventories, creature brains, the weather or the game's random rolls. Sound SHALL add no synced property and no remote call. A solo run with sound SHALL reach the same state as the same run without it.

#### Scenario: Same run with and without sound
- **GIVEN** two identical solo runs, offline, with exactly 1 player, one with the run's sound cues attached and one without
- **WHEN** both run the same 600 frames of input, through a pick-up, a crab pinch and a patrol warning
- **THEN** both end in the same simulated state

### Requirement: Loops end with the run
Every loop of a run SHALL end when its run ends, however it ends: death, the run summary, abandoning the run, or the host being lost. From that moment nobody asks for it, it takes no turn and its level reads 0, and it SHALL go out and not be cut, over `run_out_s` or over its own fade when that is shorter. A run that begins before that SHALL have loops of its own. When everything is stopped at once, what is on its way out SHALL stop too.

#### Scenario: Solo death silences the sea
- **GIVEN** a solo run, offline, at night with the `sea` and `night` loops playing
- **WHEN** the player dies and the run summary shows
- **THEN** no loop of the run is asked for, and after a second and a half none is heard

#### Scenario: Solo, the time of the last stand runs out
- **GIVEN** one offline player on their last stand, with `last_stand` at full level
- **WHEN** their time is up and the run ends with them
- **THEN** `last_stand` is gone in 0.3 s, as it is when friends are alive, and the sea goes on going out under `died`

### Requirement: Volume level
Each install SHALL keep a volume level that scales every sound and, under it, one for the music (scores, songs and radios), one for the ambience (sea, wind, rain, places), one for the effects and one for the voices (what people talk with), each 0 to 100 % in steps of 10 and whole on a fresh install. Warnings that loop (a patrol motor, the drone) are effects, so lowering the ambience or the music never hides them. It lasts across launches and is never synced to other players. A malformed stored value SHALL fall back to the default. Setting the level to 0 silences the game and changes nothing else. With exactly 1 player (solo, offline) it applies the same way.

#### Scenario: Default level on a fresh install
- **GIVEN** a fresh install with no settings file
- **WHEN** the game starts
- **THEN** the volume is at its default level

#### Scenario: The level is kept
- **GIVEN** a player who sets the volume to 30 %
- **WHEN** they quit and launch the game again
- **THEN** the volume is 30 %

#### Scenario: Only the music
- **GIVEN** exactly 1 player, offline, who sets the music to 0 %
- **WHEN** a run is played
- **THEN** no score, song or radio is heard, the sea and every effect sound as before, and it is so at the next launch

#### Scenario: Nobody talks
- **GIVEN** exactly 1 player, offline, who sets the voices to 0 %
- **WHEN** they talk with somebody
- **THEN** the line shows as before and nothing is said, and every other sound is heard

### Requirement: Generated sounds are reproducible and credited
Every generated sound file SHALL come from the repository's own sound generator and its stored parameters, and running the generator again SHALL rebuild the same files. Every shipped sound file SHALL be listed with its origin in the asset credits and in its folder's licence file.

#### Scenario: Rebuilding the sounds
- **WHEN** the generator runs on the stored parameters
- **THEN** it writes the same generated files, byte for byte on the machine that wrote them and within one step of the last bit on another
- **AND** it leaves the three recordings untouched

#### Scenario: Every file is credited
- **WHEN** the verification checks run
- **THEN** every audio file under the game's audio folders appears in its folder's licence file and in the asset credits

### Requirement: Approved recordings
A sound from outside the repository SHALL be added only after the owner has approved that file. Its author, licence and source page SHALL be recorded in its folder's licence file and in the asset credits, no own-work entry SHALL claim it, and the generator SHALL never write it. `sea`, `wind` and `thunder` are approved CC0 recordings (owner Q2 B), and every other sound is generated.

#### Scenario: A recording is credited to its author
- **GIVEN** `thunder` is an approved CC0 recording
- **WHEN** the verification checks run
- **THEN** its folder's licence file names its author, its CC0 licence and its source page
- **AND** no own-work entry claims it

### Requirement: Creature voices are data
A creature's sounds SHALL be fields of its `CreatureData` ("Sounds" group): a hurt sound played as its synced hit count grows, a windup sound played as its synced windup starts, a death sound played where it died, and a map from its brain's state names to the sound played as it turns to that state. An animal that only stands for a shark's pass on a crossing SHALL play none of its windup, state and bite sounds, for the pass has them ("Fins, mats and the current are heard"); its hurt and its death are heard. Every id SHALL be a one-shot of the standard sound bank and every state name one of its brain's. A struck creature whose data names no hurt sound plays the tuning's default hit.

#### Scenario: The moray rises
- **GIVEN** a solo run with a moray 4 tiles east of the player, already seen once
- **WHEN** its synced state turns to `RISE`
- **THEN** `moray_rise` is played once, from the right, at its bank level

#### Scenario: A crab winds up and is struck
- **GIVEN** a land crab beside the player, already seen once
- **WHEN** its windup starts and grows, and later its hit count grows by one
- **THEN** `crab_click` is played once and `hit_shell` once

#### Scenario: Solo, the shark of a pass is speared
- **GIVEN** one offline player on a raft and a shark in the middle of its pass
- **WHEN** they hit it
- **THEN** its hurt is heard

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing is heard, and every death puff of an animal; the puff of a thing that came apart plays `take_apart`, or `washed_off` while the hurricane blows, and never the animals' sound; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting and its roar are heard as "A boss comes in once" says. A sighting's carrier plays its route's call as it shows, and each feeding; as it is freed, or lost to the hurricane, it is heard as "A boat tied, mended or lost is told apart from a net cut" says. A raft stove plays as it is lit.

#### Scenario: A kill
- **GIVEN** a reef shark 2 tiles from the player
- **WHEN** a swing kills it
- **THEN** `swing`, `creature_death` and `big_splash` are played, and no hit

#### Scenario: Far off
- **GIVEN** a reef shark beyond the hearing distance
- **WHEN** it strikes
- **THEN** nothing is played

#### Scenario: Gone before it was heard
- **GIVEN** a solo run
- **WHEN** a swing arc and a death puff are freed in the frame they appear
- **THEN** nothing is played and no error is logged

#### Scenario: Solo, a camp piece taken down
- **GIVEN** one offline player who takes down a rain catcher
- **WHEN** it comes apart
- **THEN** `take_apart` is heard and `creature_death` is not

### Requirement: The creature cues never change the simulation
The cues SHALL write nothing to the session, its bodies or its creatures, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** a moray beside the solo player
- **WHEN** its state and hit count change and the cues run
- **THEN** its state, hit count, windup and place and the player's place are what they were set to

### Requirement: Day birds and rain
Each peer SHALL play a day birds bed while its player is on an island and the weather is not a squall: at the bank's day level by day, at its edge level at dawn and dusk, and not at night. It SHALL play a rain bed at the bank's rain level in every squall, on an island and at sea; on an island a roof keeps part of it out ("Under a roof the rain is further away").

#### Scenario: Day to night
- **GIVEN** a solo player on an island by day in calm weather
- **WHEN** the night falls
- **THEN** the birds bed goes from its day level to 0 and the night bed comes up

#### Scenario: A squall
- **GIVEN** the same player
- **WHEN** a squall blows
- **THEN** the rain bed is at its level and the birds bed is at 0

### Requirement: Boss and night music
While a boss's bar shows for this peer's player, the boss stem SHALL play and the danger and patrol stems SHALL be at 0. The night's songs SHALL be the run's calm music at night on an island, silent while the danger, the patrol or a boss has the turn.

#### Scenario: The tiger near
- **GIVEN** a solo player and the tiger shark 5 tiles away, its bar shown
- **WHEN** the music is read
- **THEN** the boss stem is at its level and the danger stem at 0; with the tiger 40 tiles away the boss stem is at 0

#### Scenario: A boat at night
- **GIVEN** one offline player on an island on a calm night, a night song playing
- **WHEN** a patrol boat is near enough for its march to be heard
- **THEN** the night song is asked down to 0, and a song follows the tuning's breath after the boat has gone

### Requirement: Effects duck the beds
The Ambiente and Música buses SHALL each carry a compressor keyed to the Efectos bus, so loud effects press the beds and music down for a moment.

#### Scenario: The duck is there
- **GIVEN** the game's buses
- **WHEN** they are made
- **THEN** the Ambiente and Música buses have one compressor each, whose sidechain is Efectos

### Requirement: Every sound sits in a mix tier
Every sound of the sound bank SHALL be in exactly one tier of `tools/audio/mix.json` and play within the tier's tolerance of its target loudness (its file's loudest 50 ms window plus its bank level). In a tier with a `sustain_max_db`, what a sound holds (its file's loudest `sustain_window_s` window, silence past its end, plus its bank level) SHALL NOT be above that ceiling. The alarm, cue, feedback and soft tiers SHALL each have a ceiling under their target.

#### Scenario: The tracked bank
- **GIVEN** the tracked bank and files
- **WHEN** `tools/audio/mix.py --check` runs
- **THEN** it reports nothing and exits 0

#### Scenario: A long sound held too loud
- **GIVEN** a cue whose file holds a two-second wash at its peak level
- **WHEN** `mix.py --check` runs
- **THEN** it fails naming the sound and what it holds, and `mix.py --apply` lowers its bank level until it holds no more than the ceiling

### Requirement: The cutter's engine follows its pass
While this peer's player rides a crossing with a coast guard cutter, the patrol motor loop SHALL be the cutter's alone: the boats of the island left behind have no part in it. The cutter SHALL be silent before its call and in port. Through its call it SHALL rise steadily in dB from the bank's `motor_low_db` to `motor_high_db`, stay there through the sweep, the chase and the ram, and after a pass or a loss fade linearly to silence over the bank's `cutter_fade_s`.

#### Scenario: The call
- **GIVEN** a solo player on the raft out of the coast cay, the cutter called 2 s of its 8 s ago
- **WHEN** the sound is read
- **THEN** the motor is at the dB a quarter of the way from `motor_low_db` to `motor_high_db`

#### Scenario: The light passes
- **GIVEN** the same player tied down as the sweep ends with nobody seen
- **WHEN** 2 s pass
- **THEN** the motor is at half its high level, and 2 s later silent

### Requirement: The cutter's engine is heard from its side
While the cutter is the louder motor, the loop SHALL be heard from the cutter's side (the bank's `cutter_pan`, west left, east right), and from the centre otherwise.

#### Scenario: A cutter from the west
- **GIVEN** a solo player on the raft and a cutter sweeping from the west
- **WHEN** the sound is read in the sweep
- **THEN** the motor is heard at `cutter_pan` to the left, and back in the centre once it has faded

### Requirement: The cutter's loudhailer
Each peer riding the crossing SHALL play the loudhailer once for each line the cutter's loudhailer speaks, the lines the crossing's line window shows: one each `line_s` through the call and the sweep after the riders' call, until the spot or the sweep's end, and the chase's hail `line_s` after the spot. The riders' own lines SHALL never play it. When the ram ends the crossing, each living rider SHALL hear the loudhailer's arrest line and SHALL NOT hear the arrival.

#### Scenario: Ignoring the cutter
- **GIVEN** a solo player standing on the raft through the cutter's pass
- **WHEN** the cutter spots the raft and rams it
- **THEN** the loudhailer played once for each line before the spot, once for the chase's hail and once for the arrest, and the arrival never played

#### Scenario: A crossing first heard mid-sweep
- **GIVEN** a peer that first reads a crossing whose cutter has already called two lines
- **WHEN** the next line starts
- **THEN** the loudhailer plays once, and nothing played for the two older lines

### Requirement: The cutter's siren
Each peer riding the crossing SHALL play the cutter's siren once, from the cutter's side, when the cutter spots the vessel, and SHALL NOT play it on a pass where nobody was seen.

#### Scenario: Host and client
- **GIVEN** a host and a client standing on the raft as the cutter sweeps
- **WHEN** it spots the raft and rams it
- **THEN** each peer heard the siren once and the same number of loudhailer calls

### Requirement: The cutter's sound never changes the crossing
The cutter's sound SHALL write nothing to the crossing, its riders or the session, draw no random number and add no synced property or RPC.

#### Scenario: The same pass with and without sound
- **GIVEN** the same crossing and cutter pass run twice, once with this peer's sound reading it
- **WHEN** both run to the ram
- **THEN** every step's clock, cutter state, riders, positions, captivity, meters and vessel are equal

### Requirement: The trade wind blows on the island
On an island, while the current weather is one of the sound bank's `breeze_weathers` (the trade wind), the wind loop SHALL play at the bank's `wind_breeze` level, times `wind_indoors` under a roof ("Ambience follows place, time and weather"). Riding a crossing keeps the crossing's wind level and a squall keeps its own, whichever is louder; in calm on an island the wind stays silent, but for a norte's ("The hurricane is heard"). The level is sound only and never changes the simulation. It sounds the same with exactly 1 player, offline.

#### Scenario: A breeze ashore
- **GIVEN** one offline player on an island in calm weather, the wind silent
- **WHEN** the trade wind starts
- **THEN** the wind loop plays at `wind_breeze`, and when calm returns it is silent again

#### Scenario: Louder at sea and in a squall
- **GIVEN** the trade wind blowing
- **WHEN** the levels are read for a rider on a crossing, and for a player in a squall
- **THEN** the wind plays at the crossing's level and at the squall's level, not at `wind_breeze`

### Requirement: The moray's bite is heard
A moray SHALL play its bite sound, a jaw snap and a splash, as it sinks after a bite, at the loudness of the other strikes on the player. Solo alternative: none needed.

#### Scenario: A bite is heard
- **WHEN** a moray rises, bites and sinks back into its hole
- **THEN** its bite sound plays as it sinks

### Requirement: Music is data in the sound bank
The music SHALL be Ogg Vorbis files in the sound bank, rendered from a text score (one file a piece) by a tool in `tools/audio/`, on instruments that tool synthesises. The loops SHALL be on the music bus. A lock file SHALL name, for every piece, the score and the band it was rendered from and the file that came out, and a check that needs no synthesiser SHALL fail when any of them differs. A loop SHALL last at least 25 seconds and go round with no gap and no click. No score SHALL quote a real song, and nobody SHALL sing or speak in it. Each Músico song SHALL name its loop in its own data, and the bank SHALL name the title's loop, a theme of its own for each ending and one for a run with no ending.

#### Scenario: A stale file
- **GIVEN** a piece's score changed and its file was not rendered again
- **WHEN** the tool's check runs
- **THEN** it names the piece and fails

#### Scenario: Every ending has a theme
- **WHEN** the bank is asked for any ending's theme, or for a run that ended with none
- **THEN** it names a looping entry it holds, and no two of them share one

#### Scenario: A loop goes round
- **GIVEN** any loop of the music
- **WHEN** it is decoded from just before its end to just after its start
- **THEN** there is no silence in between longer than 30 ms and no step steeper than the music around it

### Requirement: A song's music is heard by its listeners
While a Músico's song plays, each peer SHALL play that song's loop at the bank's song level when its own player hears the song (the Músico himself, within the song's radius, or riding his crossing), and SHALL keep every other song loop silent. It SHALL read only state the host already syncs. This SHALL work the same with exactly one player, offline.

#### Scenario: A lone Músico, solo
- **GIVEN** one offline player who is a Músico
- **WHEN** his son starts
- **THEN** the son's loop is asked for at the song level and the other songs at 0, and when it ends the son's loop goes to 0

### Requirement: The shell's music outlives a run
The title's loop SHALL play under every menu but a group's lobby, which has a loop of its own ("The lobby has a tune of its own"), and both SHALL be silent in a run and under the summary. The summary SHALL start its ending's theme, a lost run's after its falling tune ("The losing tune comes first and then its theme"). A run's end SHALL end the run's loops ("Loops end with the run") and keep the title's, the lobby's and the endings' loops.

#### Scenario: The summary's theme survives the run's end
- **GIVEN** the summary started its ending's theme
- **WHEN** the run's sounds stop
- **THEN** the theme still plays and the run's beds and songs are gone

### Requirement: A loop holds nothing cached at quit
A loop SHALL play a copy of its bank stream that has no resource path, made once per loop id and reused for as long as its file is in memory (on a phone a score's leaves: "A phone holds only the music it plays"), so a loop still stopping as the game quits leaves no cached resource in use.

#### Scenario: The title music at quit
- **GIVEN** the title screen with its music playing, solo and offline
- **WHEN** the game quits
- **THEN** the loop's player held a pathless copy of the music, and no cached resource is reported in use at exit

### Requirement: The drone's buzz
While the drone flies, each peer SHALL play the buzz loop at a level set by the distance from its own player to the point under the drone (full within 6 tiles, nothing beyond 30), heard from the drone's side of the screen; the loop fades out once the drone has flown off or its island goes. The buzz never changes the simulation. Solo: the same for the one player.

#### Scenario: Near and far
- **GIVEN** one offline player and the drone circling 5 tiles from them
- **WHEN** it flies off to 18 tiles from them, and then its pass is over
- **THEN** the buzz was asked at full level, then at half, then at none

### Requirement: The radio contest's music
While the contest is on the air, each peer SHALL play the contest's loop at a level set by the distance from its own player to the radio in the cave mouth (full within 4 tiles, nothing beyond 20), heard from the radio's side of the screen; the loop fades out once the show is over or its island goes. The loop is our own: a small speaker's music over static, with no song quoted, no station named and nobody speaking. The music never changes the simulation: no creature, patrol or soldier hears it. Solo: the same for the one player.

#### Scenario: Near and far
- **GIVEN** one offline player 2 tiles from the radio while the show is on the air
- **WHEN** they walk to 12 tiles from it, and then the show is over
- **THEN** the music was asked at full level, then at half, then at none

### Requirement: The generator's hum and cough
A generator whose data names sounds (the resort's: `generator_hum`, `generator_cough`) SHALL be heard on every peer from the state the host sends: while it runs, its hum loop at a level set by the distance from that peer's own player to it (as other placed sounds: full near it, nothing beyond the hearing distance), from its side of the screen, the loudest running generator when two share a hum; each time it starts running or stops running (stopped by hand, run dry or cut), its cough once, placed the same way, and lower as it stops than as it starts. One MAY also name a sound for being started: the dark lighthouse's lamp comes back with `great_lamp`, the buoy's and the freighter's wick lamps catch with `fire_light`. The first sight of a generator only seeds, so a joiner hears no old cough. A generator that names no sounds is silent. Both sounds are generated by the repository's own tool and credited like the others. The sounds never change the simulation. Solo: the same for the one player.

#### Scenario: Solo hears the generator catch, hum and die
- **GIVEN** one offline player 4 tiles west of the resort's dry generator
- **WHEN** they pour a jug in, walk out of earshot and back to 12 tiles, and the fuel runs out
- **THEN** it coughs once as it starts, the hum is asked for from the right, silenced out of earshot, softer at 12 tiles than at 4, and it coughs once more, lower, as it dies and the hum stops

### Requirement: The radio tuning in
A broadcast on El Loco's radio SHALL play the one-shot `radio_sintonia` (data, the radio's sound) on the screen of every player who hears it, and on no other: a burst of static swept through the band, a heterodyne whistle and a murmur squeezed into a small speaker's band, no words, no tune and nothing quoted. It is generated by the project's sound tool from its recipe like every generated sound, credited with them, and drawing it never changes the simulation. Solo: the one offline player hears it at each broadcast.

#### Scenario: Solo hears the tuning
- **GIVEN** one offline player tuning in a broadcast on the powered radio
- **WHEN** the broadcast plays
- **THEN** the audio service is asked to play `radio_sintonia` once

#### Scenario: The sound is in the bank
- **GIVEN** the sound bank and the sound tool's recipes
- **WHEN** they are checked
- **THEN** `radio_sintonia` is a one-shot with a generated file and its recipe, credited like the others

### Requirement: The patrol plane's engine
While the plane flies, each peer SHALL play its engine loop on the effects bus at a level set by the distance from its own player to the point under the plane (data), heard from its side, and silent once it has gone.

#### Scenario: Solo, it grows
- **GIVEN** one offline player as the plane comes in
- **WHEN** it goes from its start to overhead
- **THEN** the engine's level rises from nearly nothing to full

### Requirement: Each island has its own bed
Beside the surf, the inland bed and the lagoon, a kind of ground MAY have a bed of its own, as rows of the ambience's data (`MonteTuning.beds`: the loop, the grounds, the near and far distances, the day and night levels). Each peer SHALL hear it by the distance from its own player to the nearest cell of those grounds, and not on a crossing, dead with nobody to watch or gone; whoever watches a teammate hears those of the place that teammate is in ("Whoever watches hears"), and a crab those of the beach it walks on ("A crab has the music of the beach"). A row that is the sea on that ground SHALL also fall with the distance to the sea and be heard from the sea's side. A row MAY name the islands it is heard on (`only_on`: the id of a layout, a chain or a chain's variant), and with no ground it is the air of the whole island. The reef flats crackle; the wreck's deck and the buoy's have the iron; the river mouth has its river; the secret cay has a tone of its own. The mangrove has one by day and its frogs at night (the hammock too); the cliff has the waves breaking on it. It SHALL work the same with one offline player.

#### Scenario: Solo in the mangrove, day and night
- **GIVEN** one offline player on a beach eight tiles from the mangrove
- **WHEN** they walk into it by day, and night comes
- **THEN** its bed goes from silent to full, and at night the frogs are heard and the bed falls

#### Scenario: A cliff with no sea
- **GIVEN** a cliff inland, and one with the sea at its foot to the east
- **WHEN** a solo player stands on each
- **THEN** the waves are heard only on the second, from the right

#### Scenario: Solo, a river and a pond
- **GIVEN** one offline player beside brackish water
- **WHEN** the island is the mangrove, and then its river mouth
- **THEN** `river_run` is heard only on the second

### Requirement: Places are heard
A set piece, a standing POI and the dominoes table MAY name a voice in their data (`PlaceVoice`): a sound of the bank, the phases it is heard in and its level. A loop SHALL be heard all the while, louder the nearer and from its side, within the placed cues' hearing; a one-shot SHALL come back after a gap drawn between the voice's least and most by each peer's own dice, never the simulation's. A set piece speaks while it is open, or for good when its voice says so; the table, while a game is on: tile by tile where the game is drawn ("What is slapped down or thrown is heard to land when it is seen to"), and by its gaps where it is not. The queue at the well murmurs, the wedding plays, the buoy rings its bell, the dominoes clack. Nothing of the game hears them: they are no noise on the host's bus. One offline player hears them the same. A voice whose sound the bank does not have, or whose gap does not rise from above 0, SHALL be a content error.

#### Scenario: Solo walks up to the queue
- **GIVEN** one offline player four tiles from the queue at the well
- **WHEN** they listen, walk out of earshot, come back, and the queue comes apart
- **THEN** the murmur is full, silent, heard again, and silent for good

#### Scenario: The bell
- **GIVEN** a voice with a gap of 2 to 3 seconds, to the east
- **WHEN** 20 seconds pass
- **THEN** it is heard 6 to 10 times, always from the right, and the game's dice have not moved

### Requirement: Scattering wildlife is heard
When an ambient animal bolts from a threat, each peer SHALL play its kind's scatter sound placed at the animal, by the same hearing distance and side as the placed world cues, and nothing beyond that distance. A flock bolting together SHALL sound once. It SHALL change nothing on the simulation. One offline player hears it the same way.

#### Scenario: Solo, a flock goes up on the left
- **GIVEN** one offline player with a flock 5 tiles to their left
- **WHEN** a threat reaches it and every gull bolts within half a second
- **THEN** `wings_up` plays once, from the left

#### Scenario: Across the island
- **GIVEN** a sand crab 30 tiles from the player
- **WHEN** it bolts
- **THEN** nothing is heard

### Requirement: Ánimo is heard
For the body whose meters the HUD shows, Ánimo falling at once by the hit margin, or falling into a lower Ánimo tier, SHALL play `morale_down` once; Ánimo jumping up SHALL play `morale_up`, unless another meter jumped in the same frame, which plays `use_done` alone, or another sound tells that gain ("What another sound tells is not told again"), and then neither plays. Ánimo that climbs into a better tier with no jump SHALL play `morale_up` once, if the last jump, whatever told it, and the last climb heard were at least `animo_up_gap_s` ago in the listener's own time and the body is neither down, on its last stand nor dead. The first tier seen of a body SHALL only set where it starts.

#### Scenario: Solo, a slow fall into the low tier
- **GIVEN** one offline player at 50.5 Ánimo
- **WHEN** it drifts down to 49 in small steps
- **THEN** `morale_down` plays once, as the tier changes

#### Scenario: Solo, a joke lifts them
- **WHEN** Ánimo rises by 10 at once and nothing else moves
- **THEN** `morale_up` plays, and `use_done` does not

#### Scenario: Solo, a night beside a fire
- **GIVEN** one offline player sunk in the lowest tier at night
- **WHEN** they sit by a fire until Ánimo has climbed out of it
- **THEN** `morale_up` plays once

#### Scenario: Solo, over the line and back
- **GIVEN** one offline player whose Ánimo has just climbed into a better tier
- **WHEN** it falls back and climbs again within the minute
- **THEN** `morale_up` is not heard a second time

#### Scenario: Solo, a meal and then the fire
- **GIVEN** one offline player low in Ánimo whom a meal lifts, heard as `use_done`
- **WHEN** half a minute by the fire takes them into a better tier
- **THEN** `morale_up` is not heard for it

### Requirement: The fisherman's diesel
While the Miami fisherman's boat is on the sea of the crossing a peer rides, that peer SHALL hear its motor on a loop of its own (`pesquero_motor`), louder the nearer he is and from the side he is on, and silent once he is gone. It SHALL never play on the patrol's loop. Solo: one offline player hears the same.

#### Scenario: Solo, heard from his side
- **GIVEN** one offline player on a Strait with the fisherman's beat
- **WHEN** he comes, tows and leaves
- **THEN** his motor is heard from the west, then loudest, then from the east, then not at all

### Requirement: Sounds have words
Each sound in the bank SHALL carry the words that name what is heard, in Spanish and in English, of at most 15 letters, unless the screen already tells what it tells (a bed, a score, the player's own body and work, a menu). The verification checks SHALL fail for a sound that has no words and is not on their list of such sounds. The words SHALL name the sound and not its source when several sources share it.

#### Scenario: A new sound with no words
- **GIVEN** a sound added to the bank with no words
- **WHEN** the verification checks run
- **THEN** they fail and name it, until it gets its words or a place on the list

### Requirement: The gamepad shakes with what happens to its player
A sound in the bank MAY say how a gamepad shakes with it: its light and its heavy motor, 0 to 1, and for how long, at most 0.5 s and never for a loop. When such a sound plays on this peer and the last thing its player pressed was a gamepad, that gamepad SHALL shake so, less for a sound placed far off. No other gamepad shakes, none does while the player uses keys, and the volume changes nothing. It never changes the simulation.

#### Scenario: A hit
- **GIVEN** exactly 1 player, offline, with a gamepad in hand
- **WHEN** a crab hits them
- **THEN** that gamepad shakes for a moment, and more for a bigger blow

#### Scenario: Keys in hand
- **GIVEN** a gamepad plugged in and a player who uses the keyboard
- **WHEN** they are hit
- **THEN** the gamepad stays still

### Requirement: People and places are heard
Each peer SHALL play, from the state it already holds: the swell's call once as it is called, panned toward its side, and its crash once as it lands, with a splash if this peer's player was swept, as they are seen to reach the water ("A fall is heard as the body reaches the water"), and none when their vessel comes apart under it ("Riders are heard"); a boatman's motor once as it catches; a bell for each flower and for the cross laid at a rite point; a crackle as the scrub starts to smoulder and a louder one as it flares; a creature's voice as its voice count grows; and, on the peer that asked, a coin clink for a trade taken or given and the refuse sound for any other answer. What a person says over their head is heard as "People talk with an instrument" says. The first state seen of anything only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: A swell from the east
- **GIVEN** one player riding a raft with a swell from the east at 20 s
- **WHEN** the crossing runs past 20 s
- **THEN** `swell_call` is played once from the right, then `swell_crash` once

#### Scenario: Solo, swept off
- **GIVEN** one offline player who holds on to nothing
- **WHEN** the swell lands
- **THEN** `swell_crash` is heard at once, `big_splash` as they reach the water, once, and no `fall_in`

#### Scenario: A trade
- **GIVEN** a solo player at a trade panel
- **WHEN** the trade is taken, then given, then refused as short
- **THEN** `trade_done`, `trade_done` and `refuse` are played, unplaced

#### Scenario: Far off or silent
- **GIVEN** the drowned man, who does not talk, beside the player, and Eusebio beyond the hearing distance
- **WHEN** both calls are shown
- **THEN** nothing is played

### Requirement: The new cues never change the simulation
The cues SHALL write nothing to the session, its bodies, its people or its keepers, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** Fefa beside the solo player
- **WHEN** her call is shown and the cues run five times
- **THEN** the player's place and hers are what they were

### Requirement: The tide is heard
Each peer SHALL play, from the island's tide it already holds:
- `tide_flood` once as the water of the day's tide is seen to start over the ground, `TideCreep.TURN_S` before the turn, and `tide_ebb` once as the tide goes out, at its turn, both placed at the tidal ground (band, cave chamber, mangrove rim, tide pools) nearest its player and not at all beyond hearing.
- `tide_surge` in the place of `tide_flood` when it is the king tide that comes, placed at its nearest flooded cell, and `tide_ebb` as it goes out; and `tide_surge` for each step of the last tide on the final bar as that step starts to come, unplaced, the last one `tide_last_db` louder.
- At a turn or a step that was told so, neither of the two again; a step of the last tide still breaks its own soft wave as it arrives ("Telling the last tide"). One that could not be foreseen, or that was on its way already when this peer first saw the tide, SHALL be heard at the turn itself.
- Nothing for the day's tide while the king tide is in, nor in the frame in which it comes or goes.
- `big_splash` once if its player stands in the cave's chamber as the tide comes in, at the turn; and `tide_surge` once for each rise of the hurricane's surge, unplaced, and `tide_ebb` once when it falls to nothing.

Whoever had left the island hears none of its tides, however long that island goes on, and whoever watches a teammate hears those of the island that teammate is on. The step that carries a loose raft off with its riders is heard by them. A tide first seen (a new island) only seeds. Every id SHALL be a one-shot of the standard sound bank, and `tide_surge` SHALL be told from `tide_flood` by a tone of its own.

#### Scenario: The tide turns
- **GIVEN** one player offline standing near the sandbar's band at low tide
- **WHEN** the clock passes the next turn, then the one after
- **THEN** `tide_flood` is played once from the band, six seconds before the turn, then `tide_ebb` once, at its own

#### Scenario: Solo, the bar left behind
- **GIVEN** one offline player who has put out from the final bar with a step of its last tide still to come
- **WHEN** that step comes while they are at sea
- **THEN** no `tide_surge` is heard

#### Scenario: Solo, the king tide
- **GIVEN** one offline player on the sandbar on a run with a king tide, the day's flood due with it
- **WHEN** the clock passes that turn
- **THEN** `tide_surge` is played once, six seconds before it, and no `tide_flood`

#### Scenario: Caught in the chamber
- **GIVEN** a solo player standing in the cave's chamber at low tide
- **WHEN** the tide comes in
- **THEN** `tide_flood` is played as it starts to come, and `big_splash` at the turn

#### Scenario: The last tide
- **GIVEN** a solo player on the final bar
- **WHEN** the last tide takes its first step, then its last
- **THEN** `tide_surge` is played once at its bank level, then once `tide_last_db` louder, each as the water starts and not again as it arrives

#### Scenario: Far inland
- **GIVEN** a solo player beyond the hearing distance of every tidal cell
- **WHEN** the tide turns
- **THEN** nothing is played

### Requirement: The tide cues never change the simulation
The tide cues SHALL write nothing to the session, its bodies or the tide keeper, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** a solo player after the tide has turned
- **WHEN** the cues run three times
- **THEN** the tide, the ground's revision and the player's meters are what they were

### Requirement: What was silent is heard
Each peer SHALL play, from state it already holds: `whale_blow` as the sperm whale turns to BREATHE; `remora_suck` as the remora turns to CLING; `snake_hiss` as the boa turns to RISE and as the iguana's windup starts; `dog_growl` as a feral dog turns to GROWL and `dog_bark` as it turns to DART; `mosquito_whine` as the mosquitoes or the jejenes turn to BITE; all placed as creature cues are. A patrol SHALL be heard on the loop its `PatrolData.motor_sound_id` names (the jet-ski on `jetski_motor`, the boats on `patrol_motor`, and a crossing's cutter on the one its own tuning names), at the loudest level of the patrols on that loop, and silent once none is near. On the crossing its player rides neither loop SHALL have any of the island's patrols in it, but only the cutter ("The patrol left behind is not heard at sea"). `gofast_motor` SHALL play, placed at the smugglers' figure, when they come ashore, when they put out, and when they leave for good while ashore. On the crossing its player rides, `line_bite` SHALL play once as a fish takes the stern line, `line_snap` once as the line parts and `hit_fish` once as a fish is landed. A first look only seeds. Every one-shot id SHALL be a one-shot of the standard sound bank and `jetski_motor` a loop on the effects bus.

#### Scenario: The whale blows
- **GIVEN** one player offline with the sperm whale beside them
- **WHEN** the whale turns to BREATHE
- **THEN** `whale_blow` is played once from its side

#### Scenario: The jet-ski whines
- **GIVEN** one player offline and the jet-ski coming over the horizon
- **WHEN** the run's cues are read
- **THEN** the `jetski_motor` loop is asked for the jet-ski's swell level, and once it is gone for 0

#### Scenario: A fish on the stern line
- **GIVEN** a solo rider on a raft whose stern line is out
- **WHEN** a fish bites, and the rider reels through its runs until the line parts
- **THEN** `line_bite` is played once, then `line_snap` once

#### Scenario: The go-fast boat
- **GIVEN** a solo player hidden near the smugglers' beach by day
- **WHEN** night falls, day comes, and night falls again, and then seen, they rob and leave
- **THEN** `gofast_motor` is played four times

#### Scenario: Solo, the jet-ski left behind
- **GIVEN** one offline player and the jet-ski coming over the horizon
- **WHEN** they leave the island on the raft
- **THEN** the `jetski_motor` loop is asked for 0, and stays there

### Requirement: The cues of what was silent never change the simulation
The cues of this change SHALL write nothing to the session, its bodies, creatures, crossings or keepers, add no synced property or RPC and draw no random number.

#### Scenario: Reading only, alone
- **GIVEN** exactly 1 offline player in a run where these cues play
- **WHEN** the cues read the creatures, the patrols and the crossing
- **THEN** none of them, nor the player, is changed by it, and nothing is sent to other peers

### Requirement: The sail is heard
On the crossing it rides, each peer SHALL play, placed from the mast: `sail_cloth` when the sail is set or furled, `sail_rip` when it is torn off its yard, by the blow or by a bolt, and the crackle of a fire about every second while it burns. A bolt that falls in the sea SHALL splash from where it falls. The first sight of a crossing only seeds, so a joiner hears nothing old. `sail_rip` SHALL have words for the written sounds. With exactly 1 player, offline, it is the same, and sound never changes the simulation.

#### Scenario: Solo, the sail is worked
- **GIVEN** one offline player on a raft with its sail set
- **WHEN** they furl it
- **THEN** `sail_cloth` is played once

#### Scenario: Solo, a bolt takes the sail
- **GIVEN** one offline player on a raft whose sail is set when the first bolt falls
- **WHEN** it burns
- **THEN** `sail_rip` is played once, and the crackle again and again until the flames are out

### Requirement: A tune at a time, with quiet between
Each peer SHALL play the run's calm music one tune at a time: a tune once through, then a rest of the tuning's length, then another. When the place has more than one tune the next SHALL NOT be the one just heard; at sea, at night and in a squall it is the next of the list ("The sea and the night have tunes in turn"). The first rest of a place SHALL be the tuning's short one. On an island, by day or by night, a tune SHALL NOT be begun when a patrol boat's march would stop it before `heard_after_s`, for a player who stays where they are: when the boat's warning will be loud enough for the march by then, or its lap will bring it within earshot of it. A boat that a squall keeps in port, or that waits there after it for its turn to come out, SHALL count as about to come. The tune SHALL begin as soon as the way is clear. A boat that is here but would not be heard in that time SHALL hold nothing back, nor SHALL one whose clock stands. A tune that another music or a change of place stops before `heard_after_s` SHALL count as not heard: a place's first tune is then still its first, and a later one of an island by day is drawn again, never the one before it. At sea another music does not stop a tune ("The sea keeps its tune"). A peer whose own player is dead with nobody to watch, gone from the island or without a body SHALL ask for none; whoever watches a teammate hears the tunes of the place that teammate is in ("Whoever watches hears"), and a crab the beach's ("A crab has the music of the beach"). The tunes, the rests and which tune belongs where SHALL be data (`vitrola_tuning.tres`), so a new kind of island gets its tune by a row. This SHALL work the same with exactly one player, offline, and SHALL read only state the peer already holds: no synced property, no RPC, nothing written to the session and dice of its own.

#### Scenario: A day ashore, solo
- **GIVEN** one offline player on a reef by day with nothing near
- **WHEN** a long day is stepped through
- **THEN** each tune is asked for once through, a rest between the tuning's least and most follows it, no tune comes twice running, and every tune of the reef is heard

#### Scenario: A dead player
- **GIVEN** a tune playing, and nobody else in the run to watch
- **WHEN** this peer's player dies
- **THEN** it is asked down to 0 and none follows

#### Scenario: Solo, the first island
- **GIVEN** one offline player beside the raft of an island whose one patrol boat comes up as the run begins
- **WHEN** its first lap is over
- **THEN** no tune was asked for before the march, and the first one after it is the island's own, whole

#### Scenario: Solo, the first tune stopped in its first bars
- **GIVEN** one offline player on an island who has heard three seconds of the first tune of a place
- **WHEN** a danger takes the turn and goes
- **THEN** the same tune is the next

#### Scenario: Solo, a later tune stopped in its first bars
- **GIVEN** one offline player on an island by day who has heard its first tune whole and three seconds of the second
- **WHEN** a danger takes the turn and goes
- **THEN** the next is any tune of the island but the first one

#### Scenario: Solo, a long stay beside the raft
- **GIVEN** one offline player beside the raft of an island with one boat, which comes round faster after they have been there for five minutes, and faster yet after seven
- **WHEN** the minutes pass
- **THEN** tunes are still heard between its rounds, each for `heard_after_s` at least

#### Scenario: Solo, a boat a minute
- **GIVEN** one offline player on an island whose three boats come over the horizon a minute apart
- **WHEN** ten minutes pass
- **THEN** no tune is begun there to be stopped by a march

#### Scenario: Solo, after a squall
- **GIVEN** one offline player on an island with two boats, and a squall that has just gone
- **WHEN** the first boat has come out and gone far off, and the second still waits in port
- **THEN** no tune is begun until the second is on its rounds too

### Requirement: The place chooses the tune
The tunes SHALL come from where this peer's player is: by day on an island, the tunes of its chain family, its own first, and those that suit any island; at night on an island the night's songs; on a crossing the sea's by day, by night or in a squall; and on an island in a squall the storm's. Every chain family SHALL have a tune of its own that no other has. When the place changes the tune playing SHALL be asked down to 0 at once and the new place's first tune SHALL follow after the short rest, or as soon after it as "A tune at a time, with quiet between" lets one begin.

#### Scenario: Night falls
- **GIVEN** one offline player on an island by day, its tune playing and no patrol boat about to come
- **WHEN** the night begins
- **THEN** the tune is asked down to 0, and within the short rest one of the night's songs is asked for

#### Scenario: Pushing off
- **GIVEN** one offline player who boards a vessel
- **WHEN** the crossing is under way
- **THEN** the sea's tune is asked for after the short rest

#### Scenario: Solo, night falls with a boat on the horizon
- **GIVEN** the same player, and a patrol boat in its horizon warning
- **WHEN** the night begins
- **THEN** the tune is asked down to 0, and one of the night's songs is asked for once the boat's march has gone and the breath after it is over

### Requirement: Whose turn it is
Every score that plays in a run SHALL have a turn in the sound bank, and no other sound SHALL have one. While scores of different turns are asked for at once, only those of the highest turn SHALL be heard; the others SHALL fade out and wait paused where they were until the turn is theirs again. Scores of the same turn SHALL NOT stop one another, so whoever asks for them SHALL ask for one at a time. The order SHALL be, lowest first: the work radio, the run's calm tunes and the night's songs, music somebody nearby plays (the contest's radio, the wedding), a Músico's song, the patrol's marches, the danger's tunes and the hunt, a boss's mambo. A score asked for under the bank's turn level SHALL take nobody's turn. On an island the calm music SHALL stop for the music above it, and SHALL start anew the tuning's breath after that has gone, or as soon after it as "A tune at a time, with quiet between" lets one begin. On a crossing it SHALL wait and go on where it was ("The sea keeps its tune").

#### Scenario: A chase in the middle of a tune
- **GIVEN** one offline player on an island, a tune playing, the radio on at camp and no patrol boat about to come
- **WHEN** the danger stem is asked for
- **THEN** only the danger is heard; when it has gone the radio comes on with its next programme if the work goes on, and a tune starts after the breath

#### Scenario: A party far off
- **GIVEN** a tune playing
- **WHEN** the wedding's music is asked for under the turn level
- **THEN** the tune plays on

### Requirement: The radio changes programme
The work radio SHALL have a list of programmes, loops of the sound bank. Each time the radio comes on anew the next one SHALL be on the air, and one that has played once through SHALL give way to the next. The run's seed SHALL choose the first. While another music has the turn a programme's time SHALL NOT run.

#### Scenario: A long afternoon at the bench, solo
- **GIVEN** one offline player who works by the bench without stopping
- **WHEN** the first programme has played once through
- **THEN** the next is on, and after the last the first comes round again

### Requirement: Sounds heard all the time have takes
A one-shot in the sound bank MAY list takes besides its file: other files of the same sound, made by the repository's sound generator from the same recipe, as long and as loud as it. Each time such a sound is asked for, one of them SHALL play, never the one just heard, unless whoever asks names the take: a syllable of what somebody says, or a rope of the raft, which keeps its own. The steps, the strokes, the work on wood, sand and leaf, and the knock on the raft SHALL have at least three. A loop, and a sound that warns of or announces something, SHALL have none, but for one that speaks: the guards' `loudhailer` SHALL have three, each with other words in the same voice, which its recipe writes out. Asking for a sound SHALL NOT change for whoever asks, and the choice SHALL be made on each peer by the audio service's own dice, so it never changes the simulation. This SHALL work the same with exactly one player, offline.

#### Scenario: A walk along the beach, solo
- **GIVEN** one offline player who walks sixty steps on sand
- **WHEN** the steps' files are compared
- **THEN** no two running are the same and every take has been heard

#### Scenario: The thirst warning
- **WHEN** it is asked for five times
- **THEN** the same file plays each time

#### Scenario: Solo, a cutter goes by
- **GIVEN** one offline player whose raft a cutter hails
- **WHEN** it calls out five times
- **THEN** no two calls running are the same file

#### Scenario: A take drifts from its recipe
- **GIVEN** a recipe whose numbers changed
- **WHEN** the generator's tests run without the files being made again
- **THEN** they fail and name the files, the takes included

### Requirement: People talk with an instrument
Everybody who says a line SHALL be heard saying it on an instrument, never in a voice or in words: a person or a companion on the one their `NpcData` names (`talk_sound_id`) at their own pitch (`talk_pitch`), a soldier or a patrol boat on its `CreatureData`'s, each player on the one of their place in the party, and one of a group on the group's, a little higher or lower. No two people SHALL have both the same instrument and the same pitch. Somebody whose data names none, and the narrator, SHALL be silent.

The tune SHALL be made from the line itself: a note on its vowels, each the instrument's take of that vowel, at least five characters apart; an accent leans up; a sentence comes down to the voice's own note at a full stop, rises at a question mark, and is louder at an exclamation mark; and the line's emotion sets how high, how wide and how loud it is. The same line SHALL always be said the same way, in Spanish and in English.

The talk panel and the capture scene SHALL say each line as its letters show; showing the whole line with a press SHALL hush the rest of it. A line over a head (a call, or a bubble with no recorded voice) SHALL be said from where its speaker stands while it is said, its first notes and its ending, eight at most. At most three SHALL talk over their heads at once: a new one takes the place of the one that began first. It SHALL work the same with exactly one player, offline, and SHALL never change the simulation: no synced property, no RPC, no dice.

#### Scenario: A talk with Ramón, solo
- **GIVEN** one offline player who talks with Ramón
- **WHEN** a line of his shows
- **THEN** it is said on his trombone as its letters appear, ends on his own note, and he is quiet while the player reads

#### Scenario: A press
- **GIVEN** a line half shown in the talk panel
- **WHEN** the player presses interact
- **THEN** the whole line shows and no more of it is said

#### Scenario: Two people call out
- **GIVEN** a solo run with Fefa 3 tiles east and Garrido 3 tiles west of the player
- **WHEN** each of their calls is shown
- **THEN** Fefa's corneta is heard from the right and Garrido's bassoon from the left

#### Scenario: A quick call
- **GIVEN** four players
- **WHEN** one picks a quick call
- **THEN** every peer near enough hears it on that player's instrument, from where they stand

#### Scenario: Told, not said
- **WHEN** a line of the narrator shows in the talk panel
- **THEN** nothing is heard

### Requirement: The instruments people talk with are made here
Each instrument SHALL be five files, one a vowel, rendered by the repository's own tool from its recipe, with no recording and no human voice, all as loud as each other. The checks SHALL fail when a file is not the render of its recipe, without needing the synthesiser. The bank SHALL list an instrument as one sound on the voices bus, its takes the five vowels, and a bank with a voice that misses one SHALL be reported.

#### Scenario: A recipe changed and nobody rendered it
- **GIVEN** an instrument whose numbers changed in the recipe
- **WHEN** the audio tools' tests run
- **THEN** they fail and name it

### Requirement: What is heard keeps the listener's time
While the world runs faster than the clock on the wall (a party at rest), tunes, rests, radio programmes, fades and the pauses between two sounds SHALL last as many seconds for the listener as they do otherwise. Sounds tied to something seen (the notes of a line's letters, the strokes of a hold) SHALL follow what is seen.

#### Scenario: Solo, asleep at night
- **GIVEN** one offline player asleep, with the world at 6 times its pace
- **WHEN** a night tune starts
- **THEN** it plays once through, for as many seconds as when awake

### Requirement: The vessel is heard
Each peer SHALL hear the vessel its player rides, from the crossing state every peer already holds:
- it leaves the beach with the sound its route names, once, and not for a player who joins a crossing under way;
- under way it has the voice its route names, a loop (a motor) or a sound heard again and again after a gap (oars, a dolphin, an old turtle), until it breaks or lands; a route may name none, but one whose vessel is drawn with a motor SHALL name that motor and a start of its own;
- each stroke of a paddle is heard as the paddler's hands are drawn pulling, from the side they paddle on, for every rider;
- it coming apart, floating again and mended with a plank are each heard;
- a player's steps aboard are the deck's, not the sand's.

What a route sounds like SHALL be data on the route, checked with the rest of the content. It SHALL work the same with exactly one player, offline, and SHALL never change the simulation: no synced property, no RPC, no dice of the game's.

#### Scenario: Solo, a boat with a motor
- **GIVEN** one offline player who leaves on La Esperanza II
- **WHEN** the crossing starts
- **THEN** the motor catches and is heard running until she lands

#### Scenario: Solo, the launch that was mended
- **GIVEN** one offline player who mended the stranded launch, or the skiff
- **WHEN** they leave in it
- **THEN** a motor catches, and it is heard running until they land or it sinks

#### Scenario: Solo paddling
- **GIVEN** one offline player at the raft's east paddle
- **WHEN** they hold it for two seconds
- **THEN** two or three strokes are heard from the east, and none after they let go

#### Scenario: The raft comes apart
- **WHEN** the vessel's integrity reaches 0
- **THEN** one crash is heard, and no splash for each rider over it

#### Scenario: Walking on the almendrón
- **WHEN** a player walks on the car's deck at sea
- **THEN** each step is heard on tin

### Requirement: Leaks are heard
A leak opening SHALL be heard once from where it is, SHALL run as a loop while any leak on the vessel is open, louder with each one and from their side, and its plugging SHALL be heard. What open leaks drain SHALL never be heard, written or felt as a hit, on the host or on a client that hears of a second of it at once.

#### Scenario: Two leaks, solo
- **GIVEN** one offline player on a raft with two open leaks
- **WHEN** ten seconds pass
- **THEN** no hit is heard, and the water runs louder than with one

#### Scenario: Plugged
- **WHEN** the player plugs the last leak
- **THEN** a pop is heard and the water stops

### Requirement: Riders are heard
Going into the water, climbing back aboard, being tied down and being let loose SHALL be heard for every rider from where they are, a teammate's softer than the player's own, the splash as they reach the water ("A fall is heard as the body reaches the water"). A rider the vessel's own crash or a swell already splashed SHALL not splash again, nor one who was falling as the vessel came apart, whatever threw them.

#### Scenario: Solo, off the edge
- **GIVEN** one offline player who walks off the raft
- **WHEN** they fall in and climb back
- **THEN** a belly flop is heard, and then somebody dripping on the planks

#### Scenario: Solo, the swell that breaks the raft
- **GIVEN** one offline player who holds on to nothing, on a raft with less left than a swell takes
- **WHEN** the swell lands
- **THEN** one `swell_crash` and one `raft_break` are heard, and neither `big_splash` nor `fall_in`

### Requirement: A fire is heard
On an island, each peer SHALL hear the nearest lit fire as a loop that is full beside it and silent beyond the reach the tuning names, from its side. A fire near it SHALL be heard once as it is lit, as it starts to burn low, as it takes wood, and as it goes out: drowned when a storm blows or it was already low, stamped out otherwise. Something put on its sticks, the roast as it is done and something put in its pot SHALL each be heard once. A fire the island already held when this peer's player came SHALL only crackle.

#### Scenario: Solo, a night's fire
- **GIVEN** one offline player with a fire they built two tiles away
- **WHEN** it burns down to its last minute and they put wood on it
- **THEN** it was heard catching and crackling, then asking for wood, then taking it

### Requirement: The hurricane is heard
- The bank's `squall_weathers` SHALL hold the hurricane, so its wind, rain and thunder are a squall's and the day birds are silent.
- As it is warned, each peer on the island SHALL hear its warning once. Its howl SHALL rise over the last seconds of the warning, be full while it blows and stop as it goes, when the sound of its going plays once.
- While it or a squall blows, gusts SHALL be heard, at levels and sides each peer's audio picks and the game never reads: as they are drawn, or at gaps it picks too when none is (`a-su-tiempo`).
- On an island the wind loop SHALL be louder at each level of the norte.

#### Scenario: Solo, tying the raft
- **GIVEN** one offline player on the storm key with the hurricane warned
- **WHEN** ten seconds of the warning are left
- **THEN** its howl is already heard, and softer than when it is in

### Requirement: Lightning's mark is heard
Each peer SHALL hear the ground crackle where a bolt will fall, from its place, as the spot is marked, on an island and on a crossing; and on an island the grass burn there a moment after the bolt. Nothing SHALL be heard of a mark out of hearing.

#### Scenario: Solo, move
- **GIVEN** one offline player four tiles west of the spot a bolt picked
- **WHEN** it is marked
- **THEN** `ground_crackle` plays once from the right, before the thunder

### Requirement: The island's own small sounds
Each peer SHALL hear, once each and from its place: a palm shaking before it drops a coconut, a well's bucket going down and coming up and its rope mended, and, on an island, the night falling. A place's voice MAY name a reach, beyond which it is silent, and a level for when no wind blows.

#### Scenario: Solo, in the cave
- **GIVEN** one offline player ten tiles from the limestone cave
- **WHEN** they walk into it
- **THEN** nothing was heard of it from outside, and it drips inside

#### Scenario: Solo, the casuarinas
- **GIVEN** one offline player beside the casuarinas in a calm
- **WHEN** the trade wind starts
- **THEN** they go from a whisper to a song

### Requirement: The island's sounds never change the simulation
The sounds of this change SHALL write nothing to the session, its bodies or its structures, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Reading only, alone
- **GIVEN** one offline player beside a fire in a hurricane
- **WHEN** they are listened for five seconds
- **THEN** the fire and the player are as they would have been

### Requirement: What to dodge is heard coming
On the crossing its player rides, each peer SHALL hear a waterspout from its call until it passes, and a rock that the vessel runs into if nobody paddles from the moment it is on the sea: each a loop that grows as it comes, from the side it bears down on. The rock's SHALL stop as soon as the vessel is clear of it and return if it is not. In a squall the rock's loop SHALL start at `rock_from_squall`, louder than at any other time (`rock_from`), for the rain and the wind would cover it.

Floating sticks that the vessel runs into if nobody paddles SHALL be heard once for each lot (`sticks_ahead_id`), from their side, for each rider with a deck under them: as they come onto the sea (`hazard_lead_s`), or later as she is steered into their way, but not in the last `sticks_least_s`. Sticks that will pass by, and a mat of sargassum, SHALL NOT be heard so. Whoever joins the crossing SHALL NOT be told of sticks that are on the sea already.

#### Scenario: Solo, a rock ahead
- **GIVEN** one offline player on a raft with a rock on its course four seconds away
- **WHEN** they paddle clear of it
- **THEN** the water breaking on it was heard from its side, and stops as they clear it

#### Scenario: A rock that misses
- **WHEN** a rock comes down a lane the vessel is not in
- **THEN** nothing is heard of it

#### Scenario: Solo, a rock in a squall
- **GIVEN** one offline player on a raft in a squall, with a rock on its course
- **WHEN** it comes onto the sea
- **THEN** the water breaking on it starts at `rock_from_squall`, and is as loud at the last as out of a squall

#### Scenario: Solo, sticks ahead
- **GIVEN** one offline player on a raft with floating sticks on its course
- **WHEN** the sticks come onto the sea, and nobody paddles
- **THEN** `palos_cerca` is heard once from their side, and five seconds later `hit_palos` as they strike

#### Scenario: Solo, sticks in another lane
- **GIVEN** one offline player on a raft and sticks that come down four tiles to its side
- **WHEN** they go by
- **THEN** nothing is heard of them, unless the player paddles into their way with time to paddle out again

#### Scenario: A host and a guest
- **GIVEN** a host and a guest on one raft with sticks on its course
- **WHEN** they come onto the sea
- **THEN** each hears `palos_cerca` once

### Requirement: Fins, mats and the current are heard
Each peer SHALL hear, once each and from where it is: a fin as it comes up (the tiger's with her own sting), its lunge as the shark of the pass is drawn to rush, or its leaving when a rider shooed it; its jaws (`bite_id`) as they are seen to shut on somebody in the water, or at once when that bite is a death with no time on the ground before it, since the end of a run is the end of its sounds; the lookout's whistle for each thing they call early; a mat of sargassum that catches the vessel; and the current as it starts to push the vessel past its warning. A bite on the hull SHALL have the hull's sound and no jaws. Where no pass is drawn the lunge SHALL come just before the pass lands. A shark that was killed, or that finds nobody and no hull to bite, SHALL not be heard to lunge. The tiger, when the small shark that stands for her is killed before the strike, SHALL be heard to leave as one that was shooed.

#### Scenario: Solo, shooed
- **GIVEN** one offline player and a fin beside their raft
- **WHEN** they shoo it before it strikes
- **THEN** it was heard coming up and leaving, and no lunge

#### Scenario: Solo, one shark
- **GIVEN** one offline player on a raft
- **WHEN** a shark comes, circles and bites the hull
- **THEN** one `fin_rise`, one `shark_lunge` and the hull's blow are heard, and no `jaws_snap`

#### Scenario: Solo, the last bite
- **GIVEN** one offline player who bleeds in the water with less health than a bite takes
- **WHEN** a shark bites them and the run ends
- **THEN** one `jaws_snap` is heard, though the HUD goes with the run before the jaws are drawn shut

#### Scenario: Solo, killed in its pass
- **GIVEN** one offline player and a shark that circles their raft
- **WHEN** they kill it before it strikes
- **THEN** it is heard to die, once, and neither to lunge nor to bite

#### Scenario: Solo, the tiger's small shark
- **GIVEN** one offline player on the crossing on which the tiger comes after the raft
- **WHEN** they kill the shark of her pass before it strikes
- **THEN** her sting and one `shark_off` are heard, and neither a lunge nor jaws

#### Scenario: A guest in the water
- **GIVEN** a host on the raft and a guest who bleeds in the water beside it
- **WHEN** a shark bites the guest
- **THEN** each of the two hears one `fin_rise`, one `shark_lunge` and one `jaws_snap`

### Requirement: Whoever comes by is heard
An encounter SHALL be heard once as it comes onto the sea, from where it is, when a rider takes it, and as it is left behind, with the sounds its data names; a mood of the run can name another first sound. An empty one is silent.

#### Scenario: Solo, the balseros you robbed
- **GIVEN** one offline player in a run that robbed the other balseros
- **WHEN** their raft comes into sight
- **THEN** oars are heard, and no greeting

### Requirement: The stern line is heard
On the crossing its player rides, each peer SHALL hear the line thrown, its run as a loop while a fish runs with it, creaks that come faster as its tension rises while somebody reels, and a fish that got away. What a rider held SHALL be heard falling in after their own splash, and sinking.

#### Scenario: Solo, held too long
- **GIVEN** one offline player reeling a fish through its run
- **WHEN** the tension rises until the line parts
- **THEN** the creaks came closer and closer together before it did

### Requirement: The night, the fog and the last lights
- On a crossing by night, out of a squall, the `sea_laps` loop SHALL play.
- In a weather the bank lists as fog, the sea and the day birds SHALL be softer, and `fog_horn` SHALL be heard now and then from any side, at gaps the audio picks and the game never reads.
- From the moment the last crossing's true lights show, `florida_lejos` SHALL rise until the crossing ends. While the false ones show, `neon_buzz` SHALL be heard from their side by a player who believes them, and by nobody else.
- The coast guard cutter SHALL be heard with the engine and the siren its tuning names.

#### Scenario: Solo, the last crossing
- **GIVEN** one offline player with little hope left on the last crossing
- **WHEN** the lights come up
- **THEN** Florida is heard, and no neon

### Requirement: Hearing what the sea brings never changes the simulation
The signs of this change SHALL write nothing to the session, its bodies or its crossings, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Reading only, alone
- **GIVEN** the same crossing run twice for one offline player, once with the signs listening
- **WHEN** both end
- **THEN** their states are equal

### Requirement: The hunt is heard
- While something watches this peer's own player (`spot_shown` above 0) and they are neither in cover nor captive, the loop `eye_fill` SHALL be held at a level that grows with the eye, and be silent otherwise.
- As this peer's own player goes into cover while a soldier is ashore or a patrol boat is in sight, `hidden` SHALL be heard, no oftener than every `hidden_gap_s`.
- `lost_them` SHALL be heard once `lost_after_s` have passed with no guard chasing anybody after one did, unless somebody was caught.
- Every peer near SHALL hear `guard_grab` as a player is captured and `guard_free` as one gets free, from where they are. Whoever the coast guard brings back SHALL be heard as "The launch with no gas is heard" says, and not with `guard_free`.
- The sounds of this requirement SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a chase that is lost
- **GIVEN** one offline player and a soldier searching
- **WHEN** he chases them, and then loses them for good
- **THEN** `guard_whistle` is heard once and, after `lost_after_s`, `lost_them` once

#### Scenario: Solo, caught
- **GIVEN** one offline player chased by a soldier
- **WHEN** he catches them
- **THEN** `guard_grab` is heard once and `lost_them` is not

### Requirement: A creature's state can be a loop
- A creature's data SHALL be able to name a loop of the bank for a state of its brain (`state_loop_ids`). While any such creature is in that state within hearing, the loop SHALL be held at the level and side of the nearest, and be silent when there is none.
- A key `FROM>TO` in `state_sound_ids` SHALL be heard only as the state turns from the one to the other, and before a key that names only the state it turns to.

#### Scenario: Solo, the raid comes nearer
- **GIVEN** one offline player and a raid crab marching 18 tiles away
- **WHEN** another marches 2 tiles away
- **THEN** the one loop `crabs_march` is louder than before

### Requirement: Every animal has a voice of its own
No creature SHALL play `compass_rattle`, and none that moves near a player SHALL be mute. A strike that a brain does in one tick SHALL be heard from the state it leaves the creature in, but for a shark's: its rush (`lunge_id`) SHALL be heard as it is drawn, and its jaws (`bite_sound_id`) as they are drawn to shut, or `bite_late_s` after its strike when none are seen to. A thief listed in `robbers` SHALL be heard with its own sound in place of `robbed`. A bird colony at rest SHALL be heard by day from where it stands.

#### Scenario: Solo, the shark
- **GIVEN** one offline player with a reef shark circling
- **WHEN** its fin rises, it rushes and it bites
- **THEN** `fin_rise`, `shark_lunge` and `jaws_snap` are heard, once each and in that order

### Requirement: Holds are heard
- A timed hold whose prompt has a row in `game/resources/hand_sounds.tres` SHALL be heard on every peer near it from where the worked thing stands: its start sound as it starts, its tick each time the row's seconds pass while it lasts, and its end sound only when the hold reached its time. A teammate's SHALL be read from the row the host already sends of their work, and be softer than this player's own.
- A row's prompt that this peer's own player finishes with one press SHALL be heard once at the press.
- Repairs SHALL have work rows of their own (`work_fx_tuning.tres`): `work_hammer` for nailing and for machines, `work_saw` for oars, `work_rag` for seams, `work_sand` for pits, graves and caves.
- A step done on a carrier whose care is a repair SHALL sound `care_done`; feeding a carrier SHALL still sound `munch`.

#### Scenario: Solo, digging where the cross is
- **GIVEN** one offline player digging a buried cache
- **WHEN** they let go half way, and then dig it to the end
- **THEN** `find_box` is heard once, at the end of the second try

### Requirement: A player's own hands are heard
This peer's own player SHALL hear, once each: the use of an item by its action (eating, drinking, bandaging, taking apart, mixing, opening); a tool as it wears out, and never one set down or handed over; a thing set down; a press for a thing the bag has no room for; a fish as it comes to the bag from a hold that fishes; a try that brought up nothing; and what they wore as the wind takes it.

#### Scenario: Solo, the last blow
- **GIVEN** one offline player with a tool on its last use
- **WHEN** that use is spent
- **THEN** `tool_break` is heard once

### Requirement: Bodies and heavy things are heard
Every peer near SHALL hear, from its place: a player going under and coming up; a player lying down to rest; a thing handed from one player to another, but for a drink that is drunk out of the hand ("A friend's drink is a swallow"); a heavy find lifted, scraping each stretch it is dragged, and dropped, but for one that leaves the hands because it went in a build or a boatman took it ("A heavy find goes in with its weight"); a branch cut in the mangrove, a flare thrown and a net falling on an animal. What a peer sees for the first time SHALL make no sound.

#### Scenario: Solo, under a drone
- **GIVEN** one offline player swimming
- **WHEN** they dive for half a second and come up
- **THEN** `dive_under` and then `come_up` are heard, once each

### Requirement: The dominoes lock is heard
On the peer that has the lock's dials open, each turn of a dial and each wrong try SHALL be heard; and on every peer near, the box as it opens.

#### Scenario: Solo, the right code
- **GIVEN** one offline player at the box with its dials open
- **WHEN** they try a wrong code and then the right one
- **THEN** `lock_wrong` is heard, and then `lock_give`

### Requirement: The hands' sounds never change the simulation
The sounds of this change SHALL write nothing to the session, its bodies or its things, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Reading only, alone
- **GIVEN** one offline player standing still
- **WHEN** they are listened for five seconds
- **THEN** nothing is heard and nothing about them changed

### Requirement: Menus are heard
- One listener under the shell SHALL give every button, switch, picker, slider, hold panel, map and libreta page its sound as it enters the tree, without the screen naming one: `ui_move` as the highlight moves within `move_within_s` of a key, a stick or the mouse; `ui_press`, `ui_toggle`, `ui_slide` and `ui_back` for what is pressed; `choice_open` for a window of choices on the HUD; `map_open`, `map_close` and `page_turn` for paper. Buttons that differ SHALL be listed by node name in `game/resources/menu_sounds.tres`.
- Of what is asked for in one frame only the sound that says most SHALL play, and none in a frame where the screen played one of `spoken_for`. The map SHALL be heard to fold in the frame that hides it, so that the button or the key that folds it is not heard as well, and a run that ends with the map open folds nothing.
- The lobby SHALL sound `seat_in` as a player sits down in it ("Whoever sits down in a rematch is heard then") and `seat_out` as one who sat there leaves, and every peer SHALL hear `begin_trip` as its run begins.
- These sounds SHALL play on voices that the solo pause does not freeze.

#### Scenario: Solo, one press
- **GIVEN** the title screen on an install with no network
- **WHEN** the player presses the button that opens the settings
- **THEN** `ui_press` is heard once, and `ui_back` as they go back

#### Scenario: A screen that opens is no move
- **WHEN** a screen opens with its first button lit and nobody pressed a direction
- **THEN** `ui_move` is not heard

#### Scenario: Solo, the map is folded
- **GIVEN** one offline player with the map open
- **WHEN** they close it with "Volver", with the map's key or with Esc
- **THEN** `map_close` is heard once, and `ui_back` is not

### Requirement: Trouble is heard before it is read
- This peer SHALL hear its own player's thirst fall to `thirst_low_at` and their hunger, health and energy to `low_at`, once each until that meter has been over `rearm_above` (for thirst `thirst_rearm_above`); the start of a sunstroke; the breath running out in the water ("The last strength in the water is heard" has the crossing's); the start of the statuses listed in `alarm_sounds.tres` and the end of those it can cure; and a theft from their bag.
- Two of these warnings SHALL be at least `gap_s` apart, the worst first: health, breath, the sun, thirst, hunger, tiredness. The last strength in the water of a crossing SHALL go before them all.
- Every peer SHALL hear a player fall, die and get up: its own at full level, a teammate's from their side and at no loss for distance. While its own player is on their last stand the loop `last_stand` SHALL be held, and stop as they are up or dead.
- Every peer SHALL hear `night_near` once as dusk begins.
- What was so when the run was joined or gone on with SHALL make no sound, a death or an arrest of the last sitting among it.
- The death that ends a run SHALL be heard too, solo and on the host, and nothing of the summary SHALL be heard over its bells ("A run's end is told in order").

#### Scenario: Solo, hungry
- **GIVEN** one offline player
- **WHEN** their hunger falls to 24, rises to 30 and falls to 20
- **THEN** `hunger_low` is heard once

#### Scenario: Solo last stand
- **GIVEN** one offline player who goes down
- **WHEN** the last stand begins and they get up in time
- **THEN** `self_down` is heard, the loop beats while it lasts, and `back_up` is heard at its end

### Requirement: What goes right is heard
- This peer SHALL hear, once each as it happens: a skill level and a recipe of its own player, a way off learned, what the guards kept, a favour done, a companion who joins and one who dies, a feat of the party, and `boss_won` in place of `feat_done` for the feats listed in `boss_feats`. An animal new to its album SHALL be heard as "The album waits for the remark" says. A page of the libreta SHALL sound only when no other news did in the last 0.8 s. While a screen of the shell covers the picture a page SHALL wait, and SHALL be dropped if that screen shows its words. A level that a landing gives SHALL wait as "A landing says one thing at a time" says.
- A promise made and one kept SHALL have sounds of their own, and one kept SHALL be heard in place of `back_up`.

#### Scenario: Solo, El Tigre driven off
- **GIVEN** one offline player
- **WHEN** the party's feat `drive_off_el_tigre` is told
- **THEN** `boss_won` is heard once and `feat_done` is not

### Requirement: The raid gathers and goes home by ear
The night raid's warning SHALL play `raid_near` as the wave gathers and as it leaves the nest, and `raid_over` once no raider of it is left, for a player on that island.

#### Scenario: Solo, the last crab
- **GIVEN** one offline player on an island with a wave out of its nest
- **WHEN** the last raider is gone
- **THEN** `raid_over` is heard once

### Requirement: Prizes are counted out loud
- As each prize comes out on a run's summary it SHALL be heard once with its row: `prize`, each the next note of `prize_steps` (semitones over the first), or `prize_big` for an ending read for the first time, for a new oficio and for the last of a kind. Past the last step it SHALL stay there.
- Prizes that come out in one look, by a press or with "Reducir destellos", SHALL be strummed, `strum_gap_s` apart and in one go with those still to be heard: one sound for each, and one `prize_big` last when any of them is a big one.
- A `prize_big` that would come within `prize_big_s` of another SHALL be heard as the next `prize`.
- After the last, a higher Experiencia level SHALL be heard as one more `prize`, the next note, and never as `prize_big`: only a lost run raises it. A run that won nothing SHALL add no prize.
- The tuning SHALL say what is wrong with steps that do not start at 0 or do not go up.

#### Scenario: Solo, a level and nothing else
- **GIVEN** the summary of a solo run that won no prize and raised the level
- **WHEN** it has been on the screen for some seconds
- **THEN** `prize` is heard once and `prize_big` is not

#### Scenario: Solo, six at once
- **GIVEN** one offline player whose run won six small prizes
- **WHEN** they press to see them all before the first is out
- **THEN** `prize` is heard six times within a second, 0, 2, 4, 7, 9 and 12 semitones over the first

#### Scenario: Solo, two big ones at once
- **GIVEN** one offline player whose run won four prizes, two of them the last of their kind
- **WHEN** they press to see them all
- **THEN** `prize` is heard three times and then `prize_big` once

### Requirement: A warning is not cut by a conversation
The audio service SHALL hold 16 one-shots at once and take a voice that has finished before one still being heard.

#### Scenario: Solo, one sound too many
- **GIVEN** one offline player with every voice in use, one of which has finished
- **WHEN** another sound is asked for
- **THEN** it plays on the voice that had finished, and those still being heard go on

### Requirement: The alarms never change the simulation
The sounds of this change SHALL write nothing to the session or its bodies, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Only listening
- **GIVEN** a solo player, offline, with an alarm about to sound
- **WHEN** it is heard
- **THEN** the session, the bodies and the state of the game's dice are what they were

### Requirement: A small speaker loses no sound
What a laptop's or a phone's speaker leaves of a sound SHALL be enough to hear it: the loudest 50 ms of each WAV of the sound bank through a high-pass at `highpass_hz`, plus its bank level, SHALL be at most `max_loss_db` under its tier's target (`small_speaker` in `tools/audio/mix.json`). `tools/audio/mix.py --check` SHALL name every sound that is not. The music, whose files are Ogg, is not measured this way.

#### Scenario: The tracked bank
- **GIVEN** the tracked bank and files
- **WHEN** `tools/audio/mix.py --check` runs
- **THEN** it names no sound that a small speaker loses

#### Scenario: A sound made only of lows
- **GIVEN** a cue that is a 60 Hz tone at its tier's level
- **WHEN** `mix.py --check` runs
- **THEN** it fails, names the cue and says its recipe needs a part higher up

#### Scenario: Solo, bleeding on a laptop
- **GIVEN** one offline player with an open wound
- **WHEN** their health drains and the heartbeat plays
- **THEN** the beat has a part over 250 Hz that is no more than 9 dB under the level of an alarm

### Requirement: Whoever walks near is heard
- Each peer SHALL play a step for each stride (`stride_tiles`) that somebody else walks near its own player: `boot_step` for a soldier within `boot_tiles`, and the step of the ground under them for a teammate or a companion on their feet within `friend_tiles`, `friend_db` below the listener's own. It SHALL be heard from their side and lower the farther they are, one foot unlike the other.
- The crab a dead teammate walks as SHALL be heard with `crab_feet`, a step each `crab_stride_tiles`, and what it says SHALL be played by its player's own instrument, `crab_pitch` times as high. A peer whose player walks as a crab SHALL hear the steps from where the crab is.
- Only the nearest `most_walkers` SHALL be heard. Somebody who moved more than `jump_tiles` in one frame was put there and SHALL make no step, and the first sight of anybody makes none.
- Nothing in the game hears these steps. They SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a soldier walks past
- **GIVEN** one offline player and a soldier 5 tiles to the right
- **WHEN** he walks 4 strides, and then walks on beyond `boot_tiles`
- **THEN** four `boot_step` are heard from the right, and then nothing

#### Scenario: Solo, somebody appears somewhere else
- **GIVEN** one offline player with a soldier near
- **WHEN** he is 5 tiles away on the next frame
- **THEN** no step is heard

#### Scenario: A friend back as a crab
- **GIVEN** a party in which a dead player walks as a crab, 2 tiles to the left of a teammate
- **WHEN** it walks 3 tiles and tells a joke
- **THEN** the teammate hears 4 or 5 `crab_feet` from the left, and the joke on the dead player's instrument, higher

### Requirement: Whoever sleeps is heard
- Each player asleep (a nap, the night, a bed, or waiting for the others to wake) SHALL be heard to `snore`, from where they lie, `snore_after_s` after they lay down at the earliest (the listener's own in a party as the next point says) and then after a gap within `snore_gap_s` drawn by each peer's own dice, in the listener's own time however fast the world runs. The listener's own is lower by `own_snore_db`, and each look has a pitch of its own.
- While the listener's own player lies with one eye open, a friend being still up, their own snore SHALL NOT be heard, and the first SHALL come `eyes_shut_snore_s` after the last friend lies down. That SHALL be no less than the eyes take to close. Friends asleep near them are heard as ever.
- For `snore_after_s` after somebody of the party on the island dies or leaves, no snore SHALL be heard, not even as the listener's eyes close because nobody else is up. That SHALL be longer than the bells of a death.

#### Scenario: Solo, a night
- **GIVEN** one offline player who lies down to sleep
- **WHEN** 40 seconds of listening pass, and they get up
- **THEN** `snore` is heard 4 to 8 times, never in the first seconds, and not again once they are up

#### Scenario: A friend still up
- **GIVEN** a guest who lies down while the host goes on working near them
- **WHEN** a minute passes, and then the host lies down too
- **THEN** the guest hears no snore of their own in that minute and the first within two seconds of the host lying down, and the host heard the guest snore all along

#### Scenario: The friend who was up dies
- **GIVEN** a player who lies with one eye open, and the one friend who is up
- **WHEN** the friend dies across the island
- **THEN** the bells of `died` are heard to their end with no `snore` over them, and the player's first comes 4 seconds after the death or later

### Requirement: What works by itself is heard
Each peer SHALL play, from where it happens: `cup_ready` as a solar still or a rain catcher holds one cup more, `trap_full` as a fish trap has its catch, `box_lands` as the patrol plane's box touches the ground, `look_out` as somebody reaches the top of a lookout, and `swim_party` again and again (`swim_gap_s`) while the patrol's crew swims. The first sight of anything makes no sound. These sounds SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a cup of water
- **GIVEN** one offline player beside a rain catcher
- **WHEN** it fills one cup, and the player takes it
- **THEN** `cup_ready` is heard once

### Requirement: What is worn is heard
As this peer's own player puts something on, `wear_on` SHALL be heard, and as they take it off the same sound, lower and softer. What they no longer have was not taken off and SHALL make no such sound.

#### Scenario: Solo, a hat
- **GIVEN** one offline player with a hat in the bag
- **WHEN** they put it on, take it off, put it on again and lose it
- **THEN** `wear_on` is heard three times, the second lower

### Requirement: The next act is heard
As the HUD's row of miles shows the name of the next act, and nothing of the shell's fade covers it any more, `act_change` SHALL be heard once.

#### Scenario: Solo, into the next act
- **GIVEN** one offline player who lands on the first island of an act
- **WHEN** the arrival's card leaves and the row shows the act's name
- **THEN** `act_change` is heard once

### Requirement: A loss that goes on is not an alarm clock
While health keeps draining, `hurt_drain` SHALL be heard as it starts and then no oftener than every `drain_sound_gap_s`, in the listener's own time. The heart ("A heart beats as life runs out") is the same sound, so a cue that would fall within `heart_after_s` of a beat SHALL wait for that long; and a drain that starts within `drain_sound_gap_s` of a beat for a life that was running out SHALL have its cue only once its pace is known (three seconds), and only if the heart is not telling of it. A cue that waits SHALL be left out if the drain ends or the player falls first. The glow on the bar follows the drain as before.

#### Scenario: Solo, an open wound
- **GIVEN** one offline player who loses a little health every second
- **WHEN** 20 seconds pass
- **THEN** `hurt_drain` is heard at most twice

#### Scenario: Solo, out into the storm after a blow
- **GIVEN** one offline player at 20 Salud whose three soft beats are over
- **WHEN** they step out into the hurricane two seconds later
- **THEN** `hurt_drain` is heard as it starts to take them

#### Scenario: Solo, in and out at the end
- **GIVEN** one offline player whose heart beats in the hurricane
- **WHEN** they step into a house for a moment and out again
- **THEN** the heart beats again, and `hurt_drain` is not heard besides

### Requirement: Whoever watches hears
- While a peer's own player watches a teammate (dead, or waiting on the shore), every sound that peer places around its player SHALL be placed around the watched teammate's body instead, and the beds, the tunes, the danger music and the sounds of a crossing SHALL be those of the place that teammate is in. As the player changes whom they watch, or comes back, the ears SHALL go along at once.
- A peer whose dead player walks as a crab SHALL hear placed sounds from where the crab is, and has the beds, the tunes, the danger music and the motors of the beach it walks on, though the teammate they had watched is at sea ("A crab has the music of the beach"). What that teammate's vessel says of itself SHALL stay with the teammate.
- What a peer tells of its own player alone (their meters, bag, hands, hat, prizes, and the eye over their head) SHALL stay with their own body.
- Whom a peer watches SHALL be this peer's own business: it adds no synced property or RPC and no rule reads it. With one offline player the ears are always their own, in death too.

#### Scenario: Solo, a death
- **GIVEN** one offline player
- **WHEN** they die
- **THEN** sounds are placed around their own body as before

#### Scenario: A friend goes on
- **GIVEN** a party of two, 60 tiles apart, one of them dead and watching the other
- **WHEN** a dog barks beside the living, and another beside the dead
- **THEN** the dead player hears the first from its side, and not the second

#### Scenario: Back on their feet
- **GIVEN** a dead player who watches a teammate
- **WHEN** they are brought back
- **THEN** they hear from their own body again

### Requirement: The raft's ropes and the tow are heard
- While hands are on a rope of the raft, each peer aboard SHALL hear `rope_haul` from that rope, one pull each `haul_every_s`, or each `haul_together_s` with a second pair of hands; softer when the listener's own hands are not on it ("A rope is heard to tighten"). Letting go and taking hold again SHALL NOT make the pulls come any sooner.
- A rope that comes tight SHALL be heard once (`rope_tight`), and again only after it has been at least half slack. A hit that the tight ropes took part of SHALL be heard with `ropes_held` as well as with its own sound, unless it breaks the raft.
- While a boat has the party's raft astern and is whole, `tow_creak` SHALL be heard `tow_after_s` after the start and then after a gap within `tow_gap_s`, drawn by each peer's own dice.
- The first sight of a crossing SHALL make none of these sounds. They write nothing to the session, add no synced property or RPC, and are the same solo and offline.

#### Scenario: Solo, one pair of hands
- **GIVEN** one offline player on a raft whose ropes are slack
- **WHEN** they pull one until it is tight, and then a squall hits
- **THEN** `rope_haul` is heard 6 or 7 times, `rope_tight` once, and `ropes_held` once with the squall's own blow

#### Scenario: Solo, the raft behind
- **GIVEN** one offline player who left in a boat with their raft in tow
- **WHEN** a minute passes, and then the boat breaks
- **THEN** `tow_creak` is heard 4 to 9 times, and not again

#### Scenario: Two on one rope
- **GIVEN** two riders
- **WHEN** both pull the same rope
- **THEN** its pulls come sooner than with one

### Requirement: What friends do together is heard
- When the host lets a player throw something to another, each peer SHALL hear the throw (`throw_id`) from the giver, and then `toss_caught` from whoever caught it when it has flown there, or `toss_missed` from whoever was busy, `missed_after_s` after the throw. Whoever was hit SHALL have nothing to say before that. The pick-up sound SHALL NOT be heard for what was caught, nor a tool breaking for one thrown on its last use. A drink that is drunk as it gets there SHALL NOT be heard as caught ("A friend's drink is a swallow").
- Each peer SHALL hear a hand game from whoever it concerns: `hand_dare`, `hand_count` as each round begins, `hand_shown` when both hands are, and at the end `hand_lost` from the loser or `hand_draw`. That a player has chosen SHALL NOT be heard.
- What two others do SHALL be `others_db` softer than what the listener is part of.
- When somebody joins a run already going, everybody SHALL hear it, however far away: `stowaway` when they turn up aboard, else `tun_tun`.
- Nothing in the game hears these sounds. They write nothing to the session, and add no synced property or RPC.

#### Scenario: A coconut for somebody asleep
- **GIVEN** two players 5 tiles apart, one of them asleep
- **WHEN** the other throws them a coconut
- **THEN** the throw is heard at once, and `toss_missed` a third of a second later, from the side of the sleeper

#### Scenario: Whose turn it is
- **GIVEN** two players side by side
- **WHEN** one dares the other, they draw once and then one wins
- **THEN** `hand_dare`, `hand_count`, `hand_shown`, `hand_count`, `hand_shown` and `hand_lost` are heard, in that order

#### Scenario: Solo, nobody there
- **GIVEN** one offline player
- **WHEN** they try to throw something or to dare anybody
- **THEN** none of these sounds is heard

### Requirement: A screen answers
- A screen SHALL be able to say one of eleven things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back, aboard, knocked) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. A knock is no answer to a press and takes the place of none ("Whoever cannot come in is heard to knock"). With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a raft's name that cannot be paid for, a choice of a place that asks for what the player has not got, an ask to a trader with nothing in hand, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address, and when the host has another version or another build of the game; a full party SHALL be `no_answer`, and so SHALL a friend's house that does not answer ("A house that does not answer is told"). A port that opens SHALL be `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`. Aboard SHALL be said by a guest who goes to the boat from their summary, and is `seat_in`.
- While a direction is held the highlight SHALL tick no more often than `move_gap_s`, in a list that drops down too. A direction held since before a menu came up, with the player walking, SHALL not tick. Enter in a text field, a letter written with the gamepad and a thing sent to be made SHALL be heard as presses, a look tried on as `ui_toggle`, and the list of things to make as a window that opens and shuts.

#### Scenario: Solo, a key the game keeps
- **GIVEN** one player in "Cambiar teclas" with a row waiting for its key
- **WHEN** they press one the game keeps, and then a good one
- **THEN** `refuse` and then `ui_toggle` are heard, and nothing else

#### Scenario: Nobody at the other end
- **GIVEN** a player who pressed "Conectar" and looked away
- **WHEN** the join fails
- **THEN** `no_answer` is heard once

#### Scenario: Somebody answers and says no
- **GIVEN** a player whose game is of another version than the host's
- **WHEN** they press "Conectar"
- **THEN** `refuse` is heard once, and no `no_answer`

### Requirement: The run that stops says so
- A guest whose host is lost in a run SHALL hear `line_dropped`, or `run_kept` when the host kept the run for another day, and the title's tune SHALL come up under the window that says so. On the summary a lost host SHALL be `seat_out`.
- "Guardar y salir" SHALL be heard as `run_kept` when the run is kept and as refused when it is not. The saves made while playing SHALL make no sound.

#### Scenario: Solo, tomorrow I go on
- **GIVEN** one offline player ashore
- **WHEN** they leave the run for later
- **THEN** `run_kept` is heard once as the title comes, and no `ui_back`

### Requirement: Papers are heard as they are seen
- A sign or a found page SHALL be `page_turn` as it opens or is turned, and `note_shut` as it is put down.
- Each line written on the landing card after its first SHALL be `pencil_line`. A line that turns the leaf, and the scene that gives way to the libreta, SHALL be `page_turn` in its place. What is said over the picture of a scene is not written, and SHALL make no sound.
- The libreta SHALL be `note_shut` as it is done or left. A scene alone, or one left before the libreta opened, SHALL shut nothing.
- The storyteller's card SHALL be `card_in`, `card_wait_s` after it comes up, unless a sound that has a caption or is listed in `card_spoken_for` was heard, or a loop that has one came up, since `card_news_s` before it. While another window lies over the card it SHALL wait, and a card that has gone SHALL say nothing.

#### Scenario: Solo, the generator coughs
- **GIVEN** one offline player who starts a generator, which is heard
- **WHEN** the storyteller's card tells of it
- **THEN** `card_in` is not heard

#### Scenario: Solo, a landing read to its end
- **GIVEN** one offline player whose landing has a scene and then a libreta of more lines than two pages hold
- **WHEN** they read all of it
- **THEN** nothing is heard over the scene, `page_turn` as the libreta opens and as its leaf turns, `pencil_line` for the other lines, and `note_shut` at the end

### Requirement: The lobby says who sits down
- A guest SHALL hear `seat_in` once as their lobby first lists who is aboard. In a rematch the host's call SHALL be `guamo`, heard by whoever is called and not by the host, and the guest's own `seat_in` SHALL come later, as they go to the boat ("Whoever sits down in a rematch is heard then"); the list that is filled in then SHALL make no sound.
- When somebody else aboard changes their look and leaves it so for `look_after_s`, one syllable of that seat's instrument SHALL be heard, for each who does.

#### Scenario: Forty shirts
- **GIVEN** a lobby with a friend in it
- **WHEN** they go through three shirts in two seconds and stay with the last
- **THEN** one syllable of theirs is heard, after the last

### Requirement: A volume is heard by what it turns
- In "Sonido", a step of the ambience SHALL play `sample_ambience`, one of the voices a syllable of the player's own instrument, and one of the music `sample_music` while the run is paused, each at the volume just set, by the buttons or by the bar. The rest SHALL be heard by the button's own press, and on the bar by one `ui_slide` for each cell that it is pressed on or dragged to, there and in Ajustes. A cell that is the level already SHALL make no sound.
- A bar that only shows a level SHALL let the mouse past it and make no sound.

#### Scenario: Solo, paused
- **GIVEN** one offline player with the run paused
- **WHEN** they turn the music down a step
- **THEN** `sample_music` is heard at the new volume

#### Scenario: Solo, the effects by hand
- **GIVEN** one offline player in "Sonido"
- **WHEN** they drag the effects' bar over three cells
- **THEN** `ui_slide` is heard three times, each at the volume just set

### Requirement: The first screen does not wait for the sounds
- Opening the sound bank SHALL read no sound file. The bank SHALL name each file by its path, and a check SHALL fail for an entry that holds one.
- As it starts, the game SHALL begin to read the bank's files on a thread of their own, the title's tune first, then the lobby's, which is one press away, then the buttons' sounds, and the endings' music last. The game's own thread SHALL only take over what was read. Nothing else that is made in the background, as the next islands are, SHALL hold the reading up.
- A sound asked for before its file was read SHALL be read then and heard at once. Of a sound with several takes only the one that plays is read. Asking a loop for silence SHALL read nothing.
- On a phone the scores that come and go, all but the title's, are left for when they are asked for ("A phone holds only the music it plays"), and "every" in the scenarios below means every other file.
- When the game closes, the one file being read SHALL be waited for and no more are read.
- It SHALL be the same with exactly one offline player, and nothing in the simulation changes.

#### Scenario: Solo, a press in the first moment
- **GIVEN** the title has just come up and no sound file was read yet
- **WHEN** the player presses a button
- **THEN** its press is heard in that same frame

#### Scenario: Solo, a kept run on the title
- **GIVEN** a kept run whose islands are being made in the background while the title shows
- **WHEN** the reading goes on
- **THEN** every file is in memory without waiting for those islands

#### Scenario: Solo, a run starts
- **GIVEN** the title has shown for a few seconds
- **WHEN** the player goes ashore
- **THEN** every sound of the bank is in memory, and none is read as it plays

#### Scenario: The old way of adding a sound
- **GIVEN** an entry written with a held stream
- **WHEN** the verification checks run
- **THEN** they fail and say how an entry names its file

### Requirement: A sound comes when what makes it is seen
Each peer SHALL play a swing's sound as its stroke crosses (`swing_lead_s` before it, for the sound to swell), by the way it goes through the air: `swing_fist` for a bare hand, `swing_thrust` for a spear, `throw_out` for a thing thrown and `swing` for the rest. The hurt and the death that a swing causes SHALL wait until its blow is seen to land, and with no swing under way there they SHALL be heard at once. These sounds SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a machete and a crab
- **GIVEN** one offline player beside a crab
- **WHEN** they hit it with a machete
- **THEN** the whoosh is heard as the arm crosses and the crab's hurt after it, as the blow lands, once each

#### Scenario: Solo, a trap
- **GIVEN** one offline player with nobody swinging anything
- **WHEN** a creature is hurt
- **THEN** its hurt is heard at once

### Requirement: Whatever is seen to bite is heard to
As a creature's claws, jaws or teeth are seen to shut, on somebody or on the air, its `bite_sound_id` SHALL be heard from where it is. A creature whose state already says so at that instant names none. No creature drawn biting SHALL be without either.

#### Scenario: Solo, a pinch from the east
- **GIVEN** one offline player with a crab to the east
- **WHEN** its claw shuts
- **THEN** `crab_pinch` is heard once, from the east

### Requirement: Animals are heard to land, dive, brake and fall
Each peer SHALL play, as each is drawn and from where: `wings_up` as a bird leaves the ground and `wings_down` as it touches it, `bird_splash` as a dive ends in water and nothing as it ends on dry ground, `skid` as the run of an animal big enough to be heard braking ends (its own `skid_sound_id`: a dog, an iguana, a hutía), and `body_fall` as a dead animal comes down on the ground (`drop_plop` in the water). The beach's small birds and crabs SHALL be heard as they come back to their spot (`wings_down`) or dig themselves into the sand (`sand_dig`). A state a hit puts an animal in SHALL be heard with the blow too, never before it.

#### Scenario: Solo, a dive on the sand
- **GIVEN** one offline player with a gull over dry ground
- **WHEN** its dive ends
- **THEN** no splash is heard, and over water one is

### Requirement: The line, the bench, the weed and the wreck are heard as they are drawn
Each peer SHALL play `float_dip` as a float goes under at a nibble or a bite and `float_plop` as the line leaves the water; `bench_tap` and `bench_rasp` by turns while something is made at a bench, which the work radio answers to as to other work; `weed_off` as the last tuft of a mat of sargassum comes loose of a hull that is afloat; and `wreck_under` as the water closes over a vessel that came apart.

#### Scenario: Solo, a nibble
- **GIVEN** one offline player fishing from the shore
- **WHEN** the float dips, and later the line comes back
- **THEN** `float_dip` and `float_plop` are heard, each at its moment

### Requirement: The gust heard is the gust seen
While a storm blows, `gust` SHALL be heard as a gust is drawn crossing the screen, no two nearer than the first number of `gust_drawn_s`. With none drawn for the second number of `gust_drawn_s`, the storm's gusts SHALL come by the audio's own dice.

#### Scenario: Solo, the flashes turned down
- **GIVEN** one offline player who turned the flashes down, so no gust is drawn
- **WHEN** a squall blows
- **THEN** gusts are heard with gaps between them

### Requirement: A struck sound strikes at once
The sounds that answer to something seen to strike, shut or land, those the audio tools' tests name in `STRUCK`, SHALL reach half of their loudest within 60 ms of their start, and those tests SHALL measure it. A new one SHALL be added to that list.

#### Scenario: The crocodile's clap
- **GIVEN** the recipe of `croc_snap`
- **WHEN** it is rendered
- **THEN** the clap comes within 60 ms

### Requirement: A friend's blow and meal are heard
- When another player's health falls at once by what the bars count as a hit (survival-meters "Hits and drains are told apart"), each peer near SHALL hear `mate_hurt` once from that player, `blow_wait_s` (under a tenth of a second) after it is read and without waiting for a stroke to be drawn. From `big_hit` on it SHALL be louder and lower.
- It SHALL NOT be heard for the body the HUD shows (one's own, or the watched friend's for a dead player), for one who is down, dead, taken or gone, for the blow that puts them down, nor when a blow to the body the HUD shows was read no more than `one_blow_s` before it or is read before it is told.
- When another player is better at once and, within `meal_within_s`, their own bag or that of a player in reach has lost something eaten, drunk or applied, each peer near SHALL hear that use's own sound (`HandSoundTuning.use_ids`) once from them, `mate_db` softer than one's own. Food that also hurts SHALL be heard as the meal alone.
- Whoever feeds or bandages a friend SHALL NOT hear it a second time from the friend. A thing moved between pockets, handed over, thrown or set down SHALL NOT be heard as a meal by itself, and one handed or thrown to a friend SHALL NOT be heard as what that friend has just had, whichever comes first, the word of it or the bags.
- A friend's meal SHALL NOT take the place of the listener's own: the gap of the sound SHALL be counted apart for the two.
- What happens in the first `settle_s` after a player is first seen SHALL make none of these sounds. They write nothing to the session and add no synced property or RPC.

#### Scenario: Solo, nobody beside you
- **GIVEN** one offline player who is hungry
- **WHEN** they eat and are then hit
- **THEN** neither `mate_hurt` nor any sound of a friend's meal is heard

#### Scenario: Bitten behind your back
- **GIVEN** two players, one a few tiles to the right of the other
- **WHEN** the one on the right loses 10 health at once
- **THEN** the other hears `mate_hurt` once, from the right

#### Scenario: A friend feeds a friend
- **GIVEN** three players side by side, one of them with burnt skin
- **WHEN** the second puts aloe on them
- **THEN** the third hears `bandage` once, from the one who was burnt

#### Scenario: One blow for two, on a guest
- **GIVEN** a host and a guest
- **WHEN** one blow takes both, and the guest reads the host's health a moment before their own
- **THEN** the guest does not hear `mate_hurt`

#### Scenario: Handed to somebody who drinks
- **GIVEN** three players side by side
- **WHEN** the second hands food to the third, who gets better by something else in that instant
- **THEN** the first hears `hand_over` and not `munch`

#### Scenario: Down
- **GIVEN** two players
- **WHEN** a blow puts one of them down
- **THEN** the other hears `mate_down` and not `mate_hurt`

### Requirement: A friend's catch is heard
- When something fished flies to another player's hands and arrives, each peer near SHALL hear `fish_landed` from them, `mate_db` softer than one's own and never in its place, if the last hold they finished was a fishing one and that was no more than `landed_within_s` before.
- A cup filled with seawater SHALL NOT be heard as a catch, not even right after a cast that brought up nothing. One's own catch SHALL be heard once, as before.

#### Scenario: Solo, one's own fish
- **GIVEN** one offline player who casts the net and catches a fish
- **WHEN** it reaches their hands
- **THEN** `fish_landed` is heard once

#### Scenario: A cup of sea
- **GIVEN** two players, one of whom fills a cup from the sea
- **WHEN** it flies to their hands
- **THEN** the other hears `sea_scoop` and not `fish_landed`

### Requirement: Getting up and being dragged are heard
- When a player who rested (a siesta, a night, a bed, a wait) is awake again, `get_up` SHALL be heard from them once, `get_up_after_s` later, a teammate's softer and never in the place of one's own. Not from the dominoes table, not for one who by then is down, dead, given up, captive, taken, gone or resting again, and not when a blow took some of their health in the `struck_within_s` before they stopped resting or since.
- While a body is dragged by the arms over ground, `body_drag` SHALL be heard from it as the pull starts and then every `haul_step_px`. A move farther than `drag_jump_px` in a frame, a captive led by a soldier, a body in the water and one on a deck SHALL make no such sound.

#### Scenario: Solo, up from a siesta
- **GIVEN** one offline player at their siesta
- **WHEN** they get up
- **THEN** `get_up` is heard once

#### Scenario: Beaten out of sleep, on a guest
- **GIVEN** a host asleep and a guest beside them
- **WHEN** the host's player is hit, and the guest is told that they are up before their health is
- **THEN** the guest hears `mate_hurt` and not `get_up`

#### Scenario: Everybody up at dawn
- **GIVEN** a guest and the host, both asleep
- **WHEN** both are awake in the same instant
- **THEN** the guest hears `get_up` for themselves, and a softer one for the host

#### Scenario: Pulled out of the sun
- **GIVEN** three players, one of them down
- **WHEN** a second drags them 6 tiles over the sand
- **THEN** the third hears `body_drag` 4 to 6 times, and then no more

### Requirement: A lost signal is heard
- When a teammate goes silent or is given up as disconnected, every other peer SHALL hear `signal_gone` once, however far away they are, from their side. Both, one after the other, SHALL be one loss.
- While the whole party rests and the world runs faster, a silence SHALL be the same `PlayerNet.SILENCE_S` real seconds as by day.
- When that teammate is heard again, or takes their kept place again, `signal_back` SHALL be heard once. When they are taken out of the run instead, nothing SHALL be heard.
- A guest whose host goes silent, or whose own way to the host is dead (their player stands still for it), SHALL hear the same two, with the notice that says so. Both sounds SHALL have a caption.
- A teammate who was away already when a peer joined SHALL NOT be heard to go.

#### Scenario: Solo, no line to lose
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Gone and back
- **GIVEN** two players
- **WHEN** one goes silent, is given up, and joins again within the time their place is kept
- **THEN** the other hears `signal_gone` once and then `signal_back` once

#### Scenario: A night slept fast
- **GIVEN** a party asleep, the night many times as fast, and a dead friend whose line is fine
- **WHEN** one of their signs of life is lost on the way now and then
- **THEN** neither sound is heard

#### Scenario: The host goes silent
- **GIVEN** a guest
- **WHEN** nothing comes from the host for a while, and then it does
- **THEN** the guest hears `signal_gone` once and then `signal_back` once

#### Scenario: Only the guest's own way is dead
- **GIVEN** a guest who hears the host, and whose steps do not arrive
- **WHEN** their player stands still and the notice says that the signal is cut
- **THEN** they hear `signal_gone` once, and `signal_back` once when their steps arrive again

### Requirement: The dead who help are heard
- When a dead teammate points at a spot, each peer near it SHALL hear `anima_point` from the mark, and when they nudge a thing, `anima_nudge` from where it came to rest. Both SHALL be softer than the cue of their warning, which stays as it was.

#### Scenario: Solo, no dead to help
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** neither sound is heard

#### Scenario: A point on the right
- **GIVEN** two players, one of them dead
- **WHEN** the dead one points at a spot to the right of the other
- **THEN** `anima_point` is heard once, from the right

### Requirement: Pulling free is heard
- While something grips a peer's own player, each fresh press of interact SHALL be heard as `grip_tug`, no more often than the sound's own gap. A key held down is one press. The gap SHALL be shorter than the pulses of a held key, so each of those is heard.
- Another player's presses SHALL NOT be heard, for only the host knows of them.

#### Scenario: Solo, in its jaws
- **GIVEN** one offline player held by a creature
- **WHEN** they press interact three times
- **THEN** `grip_tug` is heard three times, and not once they are free

### Requirement: The arrow post is heard
As a player turns the journey's arrow post, each peer SHALL hear `arrow_id` from the post, never softer than `arrow_far_db`, and from no side when the post is out of hearing. A heading that a joiner is told SHALL NOT be heard. Like all the sounds of this change, it SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, another island
- **GIVEN** one offline player at the post of an island with a fork
- **WHEN** they turn the arrow
- **THEN** `arrow_turn` is heard once, from the post

#### Scenario: Somebody far away
- **GIVEN** a listener who is out of hearing of the post
- **WHEN** the arrow is turned
- **THEN** `arrow_turn` is heard from no side, at `arrow_far_db`

### Requirement: Food that turns is heard
When a kind of food loose in the player's own bag turns pasado or podrido, that player alone SHALL hear `turned_id`, at `rotten_pitch` for podrido, and not again within `turned_gap_s`. Food that came in already turned SHALL NOT be heard, nor what is tied up in a bundle, nor any of it while somebody in the party is down, on their last stand or dead.

#### Scenario: Solo, a bag of fish
- **GIVEN** one offline player with a raw fish and a piece of fruit
- **WHEN** the fish turns pasado, and the fruit a moment later
- **THEN** `fly_visit` is heard once

#### Scenario: Solo, old fish picked up
- **GIVEN** one offline player with a fresh fish
- **WHEN** they pick up fish that is pasado
- **THEN** no fly is heard

#### Scenario: A friend is down
- **GIVEN** two players, one of them down
- **WHEN** the other's food turns
- **THEN** no fly is heard

### Requirement: A thing put away is heard
A thing that goes on the drying rack, in the buried pit, in an open bundle, in the cooler, in a fish trap as bait or that sets the cauldron up SHALL be heard with `put_down` as it goes in. A tool that is put away with one of `stow_prompts` on its last use SHALL NOT be heard to break, nor a light to die. A press SHALL be judged by what the prompt offered just before it, so that it sounds the same solo and on the host, where it has done its work before anything listens, as for a guest. Taking the thing back SHALL NOT be heard with `put_down`.

#### Scenario: Solo, the last cut of a machete
- **GIVEN** one offline player whose machete has one use left, beside an open cooler
- **WHEN** they put it in
- **THEN** `put_down` is heard once, and `tool_break` is not

#### Scenario: Solo, hung and taken back
- **GIVEN** one offline player who hangs the only fish in their hand on the rack
- **WHEN** they press again and take it back, still raw
- **THEN** `put_down` was heard once, as it was hung, and taking it back is only the pick-up

### Requirement: The rack that is done is heard
Each peer SHALL hear `rack_id` from a drying rack as its catch turns dry. A rack seen dry for the first time SHALL NOT be heard.

#### Scenario: Solo, tomorrow's lunch
- **GIVEN** one offline player near a rack with fish on it
- **WHEN** the fish is dry
- **THEN** `rack_ready` is heard once, from the rack

### Requirement: A no to lying down is heard
A player whose press to rest or to deal the dominoes is answered with one of `no_rest_notes` SHALL hear `no_rest_id`, each time. The note that nobody sleeps at sea SHALL be one of them. A note that tells how a rest ended SHALL NOT be heard as a no, nor one told to a player who is still lying down, nor one that has no words for this player now (whoever is down or in the guard's hands).

#### Scenario: Solo, twice at the wrong hour
- **GIVEN** one offline player at an hour that is neither night nor siesta
- **WHEN** they ask to lie down, twice
- **THEN** `refuse` is heard twice

#### Scenario: Solo, what gets a sleeper up
- **GIVEN** one offline player asleep
- **WHEN** thirst or the hurricane wakes them, with the same line that would deny them a rest
- **THEN** `refuse` is not heard

#### Scenario: Solo, on a crossing
- **GIVEN** one offline player on the raft at sea
- **WHEN** they press the rest key
- **THEN** `refuse` is heard with the line that says why

#### Scenario: Solo, in the guard's hands
- **GIVEN** one offline player who is caught, by day
- **WHEN** they press the rest key
- **THEN** nothing is written and nothing is heard

### Requirement: A plant that gets its name is heard
When the party finds out what a plant is, each peer SHALL hear `plant_id`. What was known from before SHALL NOT be heard.

#### Scenario: Solo, tasting it
- **GIVEN** one offline player with a plant nobody can name
- **WHEN** they learn what it is
- **THEN** `recipe_new` is heard once

### Requirement: The boatman's going is heard
When a boatman leaves the island each peer SHALL hear him from where he was last seen: `motor_away_id` with his motor fixed, else `row_away_id`, `row_away_pulls` times, one each `row_away_every_s`, each `row_away_step_db` softer than the last. He SHALL be heard `away_after_s` after he is gone, for he goes as the dusk begins and `night_near` is heard at that same moment: it SHALL have rung out by then. Whoever sails on SHALL NOT hear the rest of him on the next island.

#### Scenario: Solo, both endings
- **GIVEN** one offline player near the boatman
- **WHEN** he leaves with his motor fixed, or in another run without
- **THEN** `motor_away` is heard once, or `oar_pull` four times, each softer

#### Scenario: Solo, at dusk
- **GIVEN** one offline player near a boatman who has waited all day
- **WHEN** the dusk begins, and he leaves
- **THEN** `night_near` is heard first, and he is heard once it is over

### Requirement: The old raft is heard coming apart
When wood of the raft that landed is taken for the new one, each peer SHALL hear `salvage_id` from the raft's site, `salvage_after_s` after the screen of the arrival is gone. A kept run that is gone on with lands again as it was kept, and its raft SHALL NOT be heard again.

#### Scenario: Solo, just landed
- **GIVEN** one offline player whose raft landed worn out
- **WHEN** the screen of the arrival opens
- **THEN** `take_apart` is heard once, and not before

#### Scenario: Solo, going on with that run
- **GIVEN** one offline player who left a run for later on that island
- **WHEN** they go on with it
- **THEN** `take_apart` is not heard

### Requirement: What does not fit is heard at one's feet
What is dropped because a bag is full SHALL be heard as it lands, `fell_db` softer than a thing set down, and `mate_db` softer again at a teammate's feet. Several things that land together SHALL be one sound. What is set down by hand, thrown, or a fish that was just heard to flop SHALL NOT be heard this way.

#### Scenario: Solo, no room
- **GIVEN** one offline player with a full bag
- **WHEN** they are given something and it falls
- **THEN** `put_down` is heard once, as it lands

### Requirement: A light that dies is heard
A flare that burns out, and a lamp on the ground that runs dry, SHALL be heard with `light_out_id` from where they lay, and a light in the player's own hand as its last use burns. Flares left behind with an island SHALL NOT be heard, nor a light set down on its last use, nor one that went into something built. The empty lamp that stays in the hand SHALL NOT be heard as a pick-up.

#### Scenario: Solo, out of oil
- **GIVEN** one offline player with a lit lamp on its last use
- **WHEN** it runs dry
- **THEN** `stove_hiss` is heard once, and `pickup` is not

#### Scenario: Solo, the lamp of the camp
- **GIVEN** one offline player who set a lamp down at night
- **WHEN** it runs dry there
- **THEN** `stove_hiss` is heard once, from where it stands

### Requirement: A set piece answers
A choice of a set piece MAY name a sound (`outcome_sound_id`), which SHALL be in the bank. As the choice takes effect, each peer SHALL hear it from the site. A piece taken earlier, or told to a joiner, SHALL be silent.

#### Scenario: Solo, the captain's chest
- **GIVEN** one offline player at the captain's chest
- **WHEN** they choose what to take
- **THEN** `chest_open` is heard once, from the chest

#### Scenario: A friend's choice
- **GIVEN** two players near a set piece
- **WHEN** one of them takes a choice that names a sound
- **THEN** the other hears it too, from its side

### Requirement: Small finds are heard
Each peer SHALL hear `vault_id` from a sunken yacht as its hatch gives, and `heavy_lift` from the blue hole at each dive that works at its motor. Whoever takes a page of a manual SHALL hear `page_turn`.

#### Scenario: Solo, under the water
- **GIVEN** one offline player diving at a sunken yacht
- **WHEN** its hatch gives
- **THEN** `find_box` is heard once, from the yacht

### Requirement: A vision has no sound
What only a shaken mind sees SHALL have no sound: none that tells the player it is not there, and none that says it is.

#### Scenario: Solo, somebody at the edge of the view
- **GIVEN** one offline player who is seeing things
- **WHEN** a figure, a false arrow or a false patrol shows and goes
- **THEN** nothing is heard of it

### Requirement: Things picked up in a row climb a scale
- `pickup` SHALL be played at the pitch and level of its place in a run of pick-ups. One heard within `pickup_run_s` of the last is the next of `pickup_steps` (semitones over the first) and `pickup_step_db` softer than the step under it. Past the last step it SHALL stay there. After a longer pause it SHALL start from the bottom again.
- Each run SHALL be tuned once, up to `pickup_spread` off the file's pitch, by the listener's own dice, and no step of it SHALL have a pitch of its own besides.
- A row of the raft's locker whose stack goes into the bag SHALL be heard as that pick-up alone, with no `ui_press` for the key. A row that gives nothing (it is empty, or the bag has no room) and the row that puts a stack in SHALL keep `ui_press`.
- What comes into the bag at one moment SHALL be one blip and one step, however many things it is. What is not heard as a pick-up (a thing a friend threw, a thing taken out, one sooner than the bank lets the sound repeat) SHALL take no step.
- The pause SHALL be counted in the player's seconds, whatever the world's own clock does.
- Only the listener's own bag counts. The scale writes nothing to the session, adds no synced property or RPC, draws none of the game's random numbers, and is the same solo and offline.
- The bank SHALL say what is wrong with a scale that does not start at 0 or does not go up.

#### Scenario: Solo, the raft's locker emptied
- **GIVEN** one offline player at a raft's locker with six stacks in it
- **WHEN** they take them out one after another, less than half a second apart
- **THEN** six blips are heard, each higher than the last, the sixth an octave over the first and 5 dB softer
- **AND** `ui_press` is not heard

#### Scenario: Solo, a full bag at the locker
- **GIVEN** one offline player at a raft's locker, with a bag that has no room for what is in it
- **WHEN** they press the key on a stack
- **THEN** `ui_press` is heard and no blip

#### Scenario: Solo, more things than steps
- **GIVEN** one offline player with eight things on the sand around them
- **WHEN** they pick them all up, half a second apart
- **THEN** the sixth, the seventh and the eighth blip are the same note

#### Scenario: Solo, a pause
- **GIVEN** one offline player who has picked up three things in a row
- **WHEN** they pick up another after more than `pickup_run_s`
- **THEN** it is heard at the bottom of the scale, at its own level

#### Scenario: Two friends, each with their bag
- **GIVEN** two players who pick things up at the same time
- **WHEN** one takes three things and the other five
- **THEN** each hears a scale of their own things and nothing of the other's

### Requirement: What is heard all the time does not tire
- Every take of the sounds listed in `all_the_time` in `tools/audio/mix.json`, and of every sound that has `takes` takes or more in the sound bank, the instruments people talk with among them, SHALL have at most `max_share` of its energy over `over_hz`. A sound that climbs a scale SHALL be measured at the top of it (`raised`). The bank's small spread of pitch, as often down as up, SHALL NOT be counted. `mix.py --check` SHALL fail and name the sound and the take that has more, and the audio tools' tests SHALL hold the bank to the same rule.
- What is heard hundreds of times a run (a step on a kind of ground, a stroke, the tick of a work, a menu's tick) SHALL be on that list when it is added to the game.
- A step in the brush SHALL be heard no louder than one on sand by whoever takes it, at the same gait, both weighed as an ear hears them (K-weighted, ITU-R BS.1770).

#### Scenario: Solo, off the beach and into the brush
- **GIVEN** one offline player who walks on sand
- **WHEN** they walk on into scrub or a hammock
- **THEN** their steps rustle, and are no louder than on the sand

#### Scenario: A new sound with a hiss
- **GIVEN** a sound with four takes in the bank, whatever their files are called, one of them with half its energy over 4 kHz
- **WHEN** `mix.py --check` runs
- **THEN** it fails and names the sound and that take

### Requirement: What tires can be looked up
The report of a mixed run (`tools/audio/run_mix.py`) SHALL give, for each one-shot, how many times a minute it was heard and its sharpness, and SHALL list the ten with the most of times a minute, loudness and sharpness together. Over that list it SHALL say what the measure is and what it is not.

#### Scenario: Solo, a run by the bot
- **GIVEN** the log of a whole run played alone by the bot
- **WHEN** it is mixed
- **THEN** the report ends with the ten sounds that tire most, the first of them at 100

### Requirement: The sea is heard to open and to shut
When a line of `open_lines` tells this peer's player that the guard is busy ashore and no boat of the cay sees them set off, their own lure or somebody else's signal fire, this peer SHALL hear `sea_open_id` once, `sea_after_s` later. When the sea is watched again it SHALL hear `sea_shut_id` once, in place of the all-clear of the boat whose squad was away. After the party's own smoke or noise that is also as soon as somebody is seen: the boat's alarm SHALL then be heard alone, or `sea_shut_id` `sea_after_s` later if the boat gives none. At somebody else's signal fire it SHALL be only when the guard watches the sea again, a while after the squad is back aboard (guardacostas-stealth "The guard busy at someone else's fire"), whoever is seen meanwhile: the boat's own call at the squad's return is its all-clear, and `sea_shut_id` is heard with the line that says the sea is watched. What was not heard to open SHALL NOT be heard to shut, and the boat's own call is heard then. A line of the notice row that is not shown, because a screen is over the run or the player is off the island, SHALL open nothing. The line of somebody else's signal fire waits under a sign that is being read, and SHALL be heard at once. Once the player is off the island, nothing more of it SHALL be heard. Like all the sounds of this change, it SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, smoke draws the squad away
- **GIVEN** one offline player whose fire burns far from their raft
- **WHEN** the squad goes ashore after it, and is back aboard having found nobody
- **THEN** `patrol_alert`, `sea_open` and `sea_shut` are heard, once each and in that order, and `patrol_calm` is not

#### Scenario: Solo, seen
- **GIVEN** one offline player who heard the sea open
- **WHEN** the boat gives the alarm because it saw them
- **THEN** `patrol_alert` is heard, and `sea_shut` is not

#### Scenario: Solo, a fire beside the raft
- **GIVEN** one offline player whose fire burns beside their raft
- **WHEN** the squad goes ashore after it and comes back
- **THEN** only `patrol_alert` and `patrol_calm` are heard

#### Scenario: Solo, somebody else's signal fire
- **GIVEN** one offline player who heard the sea open because the squad went to somebody else's fire
- **WHEN** a soldier sees them, and later the squad is back aboard
- **THEN** nothing is heard to shut at the sighting, `patrol_calm` is heard as the squad is back, and `sea_shut` once, 20 s later, with the line

#### Scenario: Solo, the words were covered
- **GIVEN** one offline player with a screen over the run as the squad goes ashore after their smoke
- **WHEN** they close it, and the squad is back aboard
- **THEN** `patrol_alert` and `patrol_calm` are heard, and neither `sea_open` nor `sea_shut`

#### Scenario: Solo, another boat
- **GIVEN** one offline player on a cay with two boats, one of them drawn away
- **WHEN** the other one gives its all-clear
- **THEN** `patrol_calm` is heard, and `sea_shut` only when the squad of the first is back

#### Scenario: By two ways
- **GIVEN** a guest whom the line and the call of the boat reach some frames apart, the line first
- **WHEN** the sea is watched again
- **THEN** one sound is heard: `rowed_off` if a friend is aboard, and else `sea_shut`

### Requirement: A friend rowed off is no all-clear
When a patrol boat goes on its way with a player aboard, rowed out by its squad or hauled from the water, every peer on the island SHALL hear `rowed_off_id` in place of the all-clear, once for each player taken and boat, and once for all who go in the same boat. It SHALL be heard in place of `sea_shut_id` too. While the scene of a party that was caught plays, the boat's going SHALL NOT be heard. A peer that joins later SHALL NOT hear it for whoever was taken or hauled aboard before, and SHALL hear it for whoever was still in the soldiers' hands ashore.

#### Scenario: A friend is taken
- **GIVEN** two players on an island, one of them in the squad's hands
- **WHEN** the squad is back aboard and the boat goes on its way
- **THEN** both peers hear `rowed_off` once, and `patrol_calm` is not heard

#### Scenario: Joining between the two
- **GIVEN** a player who joins while a soldier leads a friend to the dinghy
- **WHEN** the boat goes on its way with that friend
- **THEN** they hear `rowed_off`, as everybody does

#### Scenario: Solo, caught
- **GIVEN** one offline player who is caught
- **WHEN** the scene of the capture plays and the boat goes
- **THEN** neither `rowed_off` nor `patrol_calm` is heard

### Requirement: The last seconds of a whole party are heard
While this peer's own player is on the ground and nobody is left who could come (`UsePlan.may_stand_self`), the loop `last_stand_id` SHALL be held at `last_stand_far`, and at full level in the last `last_stand_loud_s`. A lone player's last stand SHALL be at full level from the first. It SHALL stop when the player is up, dead or in the guard's hands, when somebody else stands, and, but for a lone player's last stand, off the island.

#### Scenario: Solo, a last stand
- **GIVEN** one offline player
- **WHEN** their last stand begins
- **THEN** the loop is at full level at once, and stops as they get up

#### Scenario: Everybody on the ground
- **GIVEN** two players, both down, the listener with sixty seconds left
- **WHEN** the time runs down to fifteen
- **THEN** the loop goes from `last_stand_far` to full level

#### Scenario: A friend stands up
- **GIVEN** two players, both down
- **WHEN** the other one drinks their cup and stands
- **THEN** the listener's loop stops

#### Scenario: The rest are caught
- **GIVEN** two players, the listener down and the other just caught
- **WHEN** the scene of the capture holds everybody out of play
- **THEN** the loop is not heard

### Requirement: The heavy find is heard going aboard
As a raft sails with a heavy find beside it, each peer within hearing SHALL hear `lift_id` from the find, once, before it goes. A find that somebody still carries SHALL be heard put down instead. No delay SHALL be put on the launch.

#### Scenario: Solo, the motor
- **GIVEN** one offline player whose raft is ready, with the motor beside it
- **WHEN** they launch
- **THEN** `heavy_lift` is heard once, and `heavy_drop` is not

#### Scenario: Solo, nothing heavy
- **GIVEN** one offline player whose raft has no heavy find beside it
- **WHEN** they launch
- **THEN** `heavy_lift` is not heard

### Requirement: A prize that completes something is the big one
A prize of the summary that is the last of its kind (every cay, every way off, a landing with every oficio) SHALL be heard with `prize_big_id`, except a landing that this peer's player did not live to see, and except when another big one is still sounding or comes out in the same look ("Prizes are counted out loud"). Pressing an ending that nobody has read, or a cay or a way that nobody has seen, SHALL be heard as refused, but not where the press is how a row is read on a touch screen.

#### Scenario: Solo, the last cay
- **GIVEN** one offline player who has seen every cay but one
- **WHEN** the summary of a run shows them the last
- **THEN** `prize_big` is heard, and `prize` is not

#### Scenario: Solo, the last cay and the last way off
- **GIVEN** one offline player whose run showed them the last cay and the last way off
- **WHEN** the two rows come out one after the other
- **THEN** `prize_big` is heard with the first, and `prize` with the second

#### Scenario: Solo, an ending nobody has read
- **GIVEN** one player on the page of the endings
- **WHEN** they press one they have not read
- **THEN** `refuse` is heard, and `ui_press` is not

### Requirement: A keepsake's record is heard
When a run completes the record of a keepsake that this player has not opened, this peer SHALL hear `record_id` at `record_db`, once, `record_after_s` after the deed. It SHALL wait while anybody is on the ground or the scene of a capture plays, and be heard `record_after_s` after that ends. It SHALL NOT be heard when a feat, a boss or a favour was celebrated at the time of the deed or while it waited, when somebody dies while it waits or died less than `mourn_s` before the deed, nor for what was so when the run was joined or gone on with.

#### Scenario: Solo, the third crossing
- **GIVEN** one offline player with two of the three crossings that a keepsake asks for
- **WHEN** they make the third
- **THEN** `feat_done` is heard once, softly, two seconds later

#### Scenario: Solo, a feat that completes it
- **GIVEN** the same player
- **WHEN** the deed that completes the record is a feat too
- **THEN** the feat's sound is heard, and nothing after it

#### Scenario: Solo, the first capture
- **GIVEN** one offline player whose capture completes a record
- **WHEN** the scene ends and they are free
- **THEN** what the end of the scene sounds like is heard first, and `feat_done` two seconds later

#### Scenario: A friend who does not get up
- **GIVEN** two players, one of them on the ground, and a record that waits
- **WHEN** that player dies
- **THEN** `died` is heard, and `feat_done` is not, then or later

### Requirement: People at sea speak with an instrument
When a line comes up on the strip of a crossing with words in quotes, this peer SHALL hear a phrase of those words on the instrument of whoever says them, by the same rules as ashore, at `voice_db` and from where they are, once for each line, `talk_after_s` after it comes up. A line without quotes SHALL NOT be spoken. The words of somebody who was left behind SHALL NOT be spoken. Any other line that takes the strip SHALL hush it, and so SHALL a cutter that bears down, whose loudhailer has the strip. A line that was already up when a peer joined SHALL NOT be spoken.

#### Scenario: Solo, the fisherman of channel 68
- **GIVEN** one offline player on the last crossing
- **WHEN** the fisherman comes and calls to them
- **THEN** `habla_armonica` plays a phrase from where his boat tows, straight ahead, below the calls of the sea

#### Scenario: Solo, the other raft
- **GIVEN** one offline player beside another raft
- **WHEN** they give what its people ask for
- **THEN** the raft's hail is heard first, and then a phrase on the instrument of its crew

#### Scenario: Solo, a danger
- **GIVEN** one offline player to whom somebody at sea is talking
- **WHEN** a danger is called on the strip
- **THEN** no further note of the talk is heard

#### Scenario: Solo, the cutter
- **GIVEN** one offline player to whom the other raft has just called something
- **WHEN** the cutter is called out before the first note
- **THEN** no note of theirs is heard while it bears down

#### Scenario: Solo, left behind
- **GIVEN** one offline player who does not reach a castaway
- **WHEN** what he shouts as he drifts off comes up on the strip
- **THEN** no instrument is heard

#### Scenario: Solo, a turtle
- **GIVEN** one offline player who comes upon a turtle
- **WHEN** its lines come up
- **THEN** no instrument is heard

### Requirement: A dead friend's crab is heard putting its load down
When the crab of a dead player puts down what it carried, or goes away and leaves it, each peer within hearing SHALL hear `laid_id` from the thing, once, as it is seen on the ground beside the crab. A load that is not laid down there SHALL NOT be heard.

#### Scenario: A lemon for the living
- **GIVEN** two players, one of them dead and a crab
- **WHEN** the crab lays a thing beside the living one
- **THEN** `put_down` is heard once

#### Scenario: Back to watching
- **GIVEN** two players, one of them dead and a crab with a rope on its back
- **WHEN** that player goes back to watching, or is alive again
- **THEN** `put_down` is heard once, from the rope

#### Scenario: Solo, no crab
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** `put_down` is never heard for a crab, for there is none

### Requirement: The host's phone is heard in the lobby
While this peer waits in a lobby, it SHALL hear `Said.NO_ANSWER` when the host's phone goes to another app, and `Said.DONE` when the host is back. In a run the signal that goes and comes back SHALL be heard as before, and nothing else.

#### Scenario: The host answers a call
- **GIVEN** a guest in a lobby
- **WHEN** the host's phone goes to another app and comes back
- **THEN** `no_answer` is heard, and then `keepsake_pick`

#### Scenario: Solo, no lobby
- **GIVEN** one offline player
- **WHEN** their own phone goes to another app
- **THEN** none of this is heard, for nobody waits for them

### Requirement: A game of ball is heard
- As a ball is pitched to a player with a stick, each peer SHALL hear `throw_id` from the pitcher. When it is let by and is in the batter's bag, each peer SHALL hear `caught_id` from the batter, once for each of them, however many are on their way at once.
- A strike SHALL be heard from the batter when the ball is seen to be down behind them: `ball_falls_id`, and for the one that sends them out `struck_out_id` in its place. The stick's own swing SHALL be heard once, as any swing is.
- A batted ball SHALL be heard from the batter as the stick is seen to meet it: `foul_id`, `hit_id` or `homer_id`, one of them alone.
- Whoever catches it SHALL be heard with `ball_out_id`, in place of `caught_id`. A ball that comes to lie on the ground with nobody under it SHALL be heard from there with `ball_falls_id`, once. Another thing of that kind that already lay there, or is laid there later, SHALL NOT be taken for it. With several up at once, the one that is caught SHALL be the one that was to come down nearest to whoever has it.
- What `ball_falls_id` is written as, for a player who cannot hear, SHALL be true of whatever may be pitched.
- While a player is on the ground or fights not to be, `struck_out_id`, `homer_id` and `ball_out_id` SHALL NOT be heard. `ball_falls_id`, `hit_id` and `caught_id` are heard in their place.
- What the listener has no part in SHALL be `others_db` softer. A dead player SHALL hear it as the friend they watch does.
- Like all the sounds of this change, these write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, a stick and no pitcher
- **GIVEN** one offline player with a coconut in the bag and a stick in hand
- **WHEN** they swing at nothing
- **THEN** the swing is heard once, as before, and nothing of a game of ball

#### Scenario: Let by
- **GIVEN** a host and a guest, one with a stick in hand
- **WHEN** the other throws them a coconut and they do not swing
- **THEN** both peers hear `throw_out` and then `toss_caught`, once each, whoever pitched

#### Scenario: Two on their way
- **GIVEN** a player with a stick in hand who does not swing
- **WHEN** a friend throws them two coconuts, the second before the first has arrived
- **THEN** `throw_out` is heard twice, then `toss_caught` as each one is in the bag, and `pickup` is not

#### Scenario: Three strikes
- **GIVEN** a player at bat
- **WHEN** they swing far too early three times
- **THEN** `ball_down` is heard after the first and the second, and `strike_call` after the third

#### Scenario: A homer that falls on the sand
- **GIVEN** a player at bat, and nobody where the ball comes down
- **WHEN** they hit it clean
- **THEN** `throw_out`, `bat_homer` and `ball_down` are heard, in that order, and `bat_crack` is not

#### Scenario: Out
- **GIVEN** a host who pitched and stands where the ball comes down
- **WHEN** the guest hits it
- **THEN** both peers hear `ball_out` once, and neither `toss_caught` nor `ball_down`

#### Scenario: A friend on the ground
- **GIVEN** three players, one of them down or fighting not to be
- **WHEN** another hits a homer, then one that is caught, and then strikes out
- **THEN** `bat_crack`, `toss_caught` and `ball_down` are heard, and `bat_homer`, `ball_out` and `strike_call` are not

### Requirement: What another sound tells is not told again
What a peer's own player gains SHALL NOT be heard with the bag's `pickup`, nor with the meters' `use_done` or `morale_up`, when a sound of the moment itself tells it: something thrown that they caught, a drink from a friend's hand, a pitch they let by, an out, a hit they batted or pitched, a deal, and what the coast guard's station gave them. That SHALL hold for one gain of the bag and for `TOLD_S` after the word of it, so that a guest whom the word and the gain reach at two times hears one sound. What is picked up after that SHALL be heard as ever. It SHALL hold for the player's own gains while the screen still shows the friend they watch.

#### Scenario: A catch and then a find
- **GIVEN** a player who has let a pitch by and has the coconut
- **WHEN** they pick up a piece of cloth right after
- **THEN** `toss_caught` is heard for the first, and `pickup` for the second

#### Scenario: Set ashore while watching a friend
- **GIVEN** a guest who was rowed away with little to drink, and watches the host
- **WHEN** they are set ashore, and what they drank reaches them a moment after the word of it
- **THEN** they hear `out_of_gas` and `put_down`, and no `use_done`

#### Scenario: Solo, one's own cup
- **GIVEN** one offline player who drinks from their own bag
- **WHEN** their thirst rises
- **THEN** the meters are heard as ever: nobody's hand told of it

### Requirement: The launch with no gas is heard
- When the coast guard sets a taken player ashore, every peer SHALL hear `launch_id` in place of `free_id`, wherever they are, from the side where that is: `launch_db` for a friend, and at full level for oneself. Two who are set ashore within `one_moment_s` SHALL be one launch, at full level and from no side for each of them when it lands them together, and no launch SHALL start while another is still heard. Whoever is given a bag of food SHALL hear `jabita_id` `jabita_after_s` later, and nobody else SHALL.
- When the station sends the whole party back, every peer SHALL hear `launch_id` once, `launch_after_s` after they land, and `jabita_id` after it.
- As a player is rowed away, nothing more than the boat's own `rowed_off_id` SHALL be heard.
- Whoever gets free in any other way SHALL be heard with `free_id` as before. Right after the scene of a capture that MAY be up to `one_moment_s` later.

#### Scenario: Solo, sent back from the station
- **GIVEN** one offline player who is caught on a cay
- **WHEN** the scene ends and they are back at the first cay with the cook's bag
- **THEN** `take_away`, `out_of_gas` and `put_down` are heard, in that order and once each, and neither `guard_free`, `pickup` nor `use_done`

#### Scenario: A friend set ashore
- **GIVEN** a host, and a guest who was rowed away
- **WHEN** the launch has no gas and leaves the guest on the beach with a bag of food
- **THEN** both hear `out_of_gas` once, the guest hears `put_down` after it, and nobody hears `guard_free`

#### Scenario: Twice on one island
- **GIVEN** a player who was set ashore on this island before
- **WHEN** they are set ashore again, with no bag of food
- **THEN** `out_of_gas` is heard, and `put_down` is not

#### Scenario: Solo, let go where they stand
- **GIVEN** one offline player who is caught a second time on one visit
- **WHEN** the scene ends and the captain lets them go on the same cay
- **THEN** `guard_free` is heard within `one_moment_s`, and neither `out_of_gas` nor `put_down`

### Requirement: A deal is one sound
While something is in the player's hand, the press that asks a trader for a row SHALL NOT be heard: the answer is, `trade_done` or `refuse`. With nothing in hand nobody is asked, the window says so, and `refuse` SHALL be heard in place of the press. What a deal or a gift gives SHALL NOT be heard with `pickup` nor with the meters' cues. Only whoever made the deal SHALL hear it.

#### Scenario: Solo, a deal, a no and an empty hand
- **GIVEN** one offline player at a trader's panel
- **WHEN** they press for a row they can pay, then for one they cannot, and then with nothing in hand
- **THEN** `trade_done`, `refuse` and `refuse` are heard, one for each press

#### Scenario: A guest's deal
- **GIVEN** a guest at a trader's panel
- **WHEN** the host agrees to the deal
- **THEN** the guest hears `trade_done` alone, and the host hears nothing of it

### Requirement: A finger's choice is heard as a key's
On a phone, a tap that does what is lit in a window of choices SHALL be heard as the interact key is: with the press, or with nothing where what it does has its own sound.

#### Scenario: Solo, a question and a locker
- **GIVEN** one offline player on a phone
- **WHEN** they tap the lit answer to a question, and then the lit row of a locker
- **THEN** `ui_press` is heard for the first, and `pickup` alone for the second

### Requirement: A living carrier dives
When the vessel that gives out at sea is alive (La Vieja), the riders SHALL hear her dive, with the splash that goes with it, and not the crash that "The vessel is heard" gives a vessel that comes apart. The words written for a vessel that breaks SHALL be true on every other one.

#### Scenario: Solo, on the turtle
- **GIVEN** one offline player crossing on La Vieja
- **WHEN** her strength runs out
- **THEN** they hear a big splash, and nothing says that a raft broke up

### Requirement: A woman's voice and a man's
The voice under a player's lines, their snore, the syllable tried in "Sonido" and the one a friend says in the lobby SHALL keep the instrument of their look slot, and sound higher for a woman than for a man in the same slot. The slots' own four people sound as before. It works the same with exactly 1 player.

#### Scenario: Solo, a woman in the first slot
- **GIVEN** exactly one offline player, a woman
- **WHEN** her character says a line
- **THEN** it has the first slot's instrument, higher than the man of that slot

### Requirement: A run's end is told in order
- What a run's summary has to say SHALL be heard one thing after another: the bells of the last death while they still ring, the cheer of a record, each prize with its row, a higher level, and the tune of a lost run (`lost_tune`) last.
- Nothing of it SHALL come out while the fade of the run's end, a scene, a page or a window is over the summary, nor in the first half second after a page or a window is closed (`PRIZE_FIRST_S`), when its button is heard.
- The first of it SHALL come no sooner than `BELLS_S` after the last death of the run, however the run ended, also with "Reducir destellos", which only makes the prizes come together. A run that ended longer after its last death SHALL NOT wait for bells. The tune of a landing or of a party that stayed SHALL wait for those bells too, and come at once when none ring.
- The tune of a lost run SHALL be heard once, `lost_after_s` after the last thing told (the cheer is one of them), `lost_after_big_s` after a big prize, or as the bells end when there was nothing to tell. A run with a scene before its summary SHALL have it over the scene in its place, `BELLS_S` after it began, and should the scene be over before the tune is, what is still to be told SHALL wait for it. A scene that is left before the tune SHALL leave it for the end of the telling.
- It SHALL NOT be heard by whoever lived to see a landing, by a party that stayed, by whoever was alive when a dropped line cut their run short or when they left it or gave it up, nor by whoever opened a page or a window over the summary before it came. A player who had died before their party landed SHALL hear it.
- A press that brings out at once all that was still to come, a phone's back too, SHALL be heard as one strum ("Prizes are counted out loud") and nothing else. It, the level and the tune SHALL still wait for the bells and the cheer. Only a press while the tune of a scene still sounds SHALL be heard at once, before that tune is over and before the cheer of a record; the cheer and the level SHALL wait for the tune.
- Each peer SHALL hear the end of its own run, from its own summary. These sounds write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and are the same solo and offline.

#### Scenario: Solo, two prizes and a level
- **GIVEN** one offline player whose death ends a run that won two small prizes and a level
- **WHEN** the summary comes up
- **THEN** `died` rings with nothing of the summary over it, only what is going out of the run, and `prize` is first heard once the bells have ended (2.4 s) and the picture is clear, never sooner, and then with each row, once more and higher for the level, and then `lost_tune`, and nothing of it twice

#### Scenario: Solo, nothing won
- **GIVEN** one offline player whose death ends a run that won nothing
- **WHEN** the summary comes up
- **THEN** `lost_tune` is heard once the bells have ended (2.4 s) and the picture is clear, and nothing else is

#### Scenario: A friend had landed
- **GIVEN** two players on the last island of the journey, one of whom has crossed and waits on the far shore
- **WHEN** the other dies, which ends the run
- **THEN** whoever died hears nothing over the bells, and then what they won and `lost_tune`, and the one who landed hears `landing_tune` as the bells end

#### Scenario: Solo, a scene left early
- **GIVEN** one offline player sent back by a cutter, who has read that scene before
- **WHEN** they leave it with Esc before its tune came
- **THEN** the prizes and the level are heard, and `lost_tune` once, after them

#### Scenario: Solo, a scene left at once
- **GIVEN** one offline player who is sent back with two things won, and leaves the scene they know after half a second
- **WHEN** the summary tells how it went
- **THEN** `prize` is first heard half a second later, and `lost_tune` once, after all of it

#### Scenario: Solo, a scene over before its tune
- **GIVEN** one offline player who is sent back with two things won, and is through the scene at 4 s
- **WHEN** the summary comes up with `lost_tune` still sounding
- **THEN** `prize` is not heard before the tune is over, unless they press to see it all

#### Scenario: The host is gone
- **GIVEN** a guest whose player is alive
- **WHEN** the host's line drops for good and the summary comes up
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a page over the summary
- **GIVEN** one offline player who opens "Recuerdos", "Tu oficio" or "Tu pinta" over the summary before all of it is told
- **WHEN** they stay there for a while and close it
- **THEN** the ending's theme began with the page, nothing of the run is heard meanwhile, the prizes still to come and the level are heard from half a second after they close it, and `lost_tune` is not

#### Scenario: Solo, a run given up
- **GIVEN** one offline player on their feet who gives the run up from its menu, once it counts
- **WHEN** its summary has told what it was worth
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a press for all of it
- **GIVEN** one offline player whose lost run won four small prizes, one of them out
- **WHEN** they press to see the rest
- **THEN** `prize` is heard three times, `strum_gap_s` apart and each higher than the last, then once for the level, and then `lost_tune`

### Requirement: A record is cheered when it is seen
The raft on the summary's strip SHALL set out once the picture is clear. While the bells of a death ring it SHALL get to its mile no sooner than they end; a run too far for that SHALL sail on past them at its usual speed. With "Reducir destellos" the raft is there at once, and its cheer waits all the same. A run that got further than the best one before it, or landed sooner than any before it, SHALL be cheered once (`morale_up`), as the raft is there and never over the bells, and its first prize SHALL come `AFTER_CHEER_S` later. The raft's way there makes no sound, and neither does a run that is no record.

#### Scenario: Solo, further than ever
- **GIVEN** one offline player who dies further out than any run before
- **WHEN** the summary comes up
- **THEN** `morale_up` is heard as the raft gets there, no sooner than the bells end (2.4 s), and the first `prize` `AFTER_CHEER_S` after it

### Requirement: Whoever sits down in a rematch is heard then
- When the host calls everybody to another trip, the host SHALL hear `seat_in` for a friend who still reads their summary as they come to stand in the lobby, and not as their name comes. For whoever reads nothing it SHALL be `seat_after_s` after their name came. Whoever goes from the lobby to read SHALL make no sound while their name is there. `seat_out` SHALL be heard only for whoever had sat down, and not for a friend who goes home from their summary.
- A guest who goes to the boat from their summary SHALL hear `seat_in` in place of the button's press. On a guest's screen everybody listed stands there, and is heard as in any lobby.
- A syllable SHALL be heard only for a change from one look to another, and not for whoever comes, goes or moves up a place.

#### Scenario: A friend still reads
- **GIVEN** a host and a guest over a network whose run has ended
- **WHEN** the host calls another trip and the guest presses "Al bote" three seconds later
- **THEN** the guest alone hears `guamo` at the call, both hear `seat_in` at the press, and nobody hears a syllable

#### Scenario: A friend goes home from their summary
- **GIVEN** a host in the lobby of another trip whose friend still reads how it went
- **WHEN** the friend goes back to the title
- **THEN** the host hears neither `seat_in` nor `seat_out`

#### Scenario: Solo, nobody sits down
- **GIVEN** one offline player in the lobby of another trip
- **WHEN** they wait there
- **THEN** neither `seat_in` nor a syllable is heard

### Requirement: A raft's name that cannot be paid is refused
A press on a name for the raft that the player cannot pay for SHALL be heard as `refuse` and not as a button, except on a phone, where a tap is how the row is read.

#### Scenario: Solo, too few recuerdos
- **GIVEN** one offline player with fewer recuerdos than a name costs
- **WHEN** they press its row
- **THEN** `refuse` is heard, `ui_press` is not, and nothing is taken from them

### Requirement: A call waits for the picture
While the shell's fade covers the picture, the voice of whoever calls out SHALL wait, as the window with their words does, and SHALL start as the fade ends, or `call_cover_wait_s` after the call if it does not. That number SHALL be the window's own. A call over a clear picture and a line over somebody's head SHALL be heard at once. This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, a neighbour calls as one lands
- **GIVEN** one offline player whose screen is still black
- **WHEN** a neighbour calls out to them
- **THEN** nothing is heard until the picture comes, and then their voice, with their words

#### Scenario: Solo, a fade that stays
- **GIVEN** one offline player under a fade that does not end
- **WHEN** somebody calls out
- **THEN** they are heard `call_cover_wait_s` later

### Requirement: A boss comes in once
- `boss_sting` SHALL be heard as a boss's bar shows for this peer's player, and again for that boss only after its bar has been away for more than `boss_again_s`.
- `boss_rage` SHALL be heard only from a boss whose bar has a line for its fury, once, as it turns furious while its bar is up, and not before the blow that did it is seen to land. A boss met furious already SHALL NOT be heard to turn.

#### Scenario: Solo, along the edge of its ground
- **GIVEN** one offline player who has met the tiger
- **WHEN** they walk out of its reach and back in, four times in half a minute
- **THEN** `boss_sting` was heard once

#### Scenario: Solo, the old crocodile
- **GIVEN** one offline player beside El Viejo
- **WHEN** his health falls under half
- **THEN** `boss_rage` is not heard

#### Scenario: A host and a guest
- **GIVEN** a guest near the tiger and a host far from it
- **WHEN** it comes in and later turns furious
- **THEN** the guest hears each once and the host neither

### Requirement: A weapon breaks on what it struck
`tool_break` SHALL wait until the blow this peer's player is striking is seen to land. With no blow on its way (a tool worn out at work, a guest told of it after the stroke) it SHALL be heard at once.

#### Scenario: Solo, the last use of a machete
- **GIVEN** one offline player with a machete on its last use
- **WHEN** they hit an animal with it
- **THEN** `tool_break` is heard once, as the blow lands, and not at the press

### Requirement: An animal studied, fed and asleep is heard
- While this peer's own player watches an animal for the libreta, or the hurricane from shelter, `pencil_line` SHALL be heard softly `note_after_s` into the note and then every `note_every_s`, not in its last `note_end_s`, and no more once the watching ends. It SHALL NOT be heard while their hands are at work, at the button or at a bench, nor while they rest or play dominoes, though the note goes on.
- When what this peer's player hands to an animal has left their bag, that animal's `fed_sound_id` SHALL be heard from it at its `fed_pitch`, by that player only. An animal that takes nothing SHALL NOT be heard to eat, nor SHALL food that leaves the bag another way.
- A feral dog that took meat, out of a hand or off the ground, SHALL be heard with one `munch` as it stops to eat, by each peer near it, and so SHALL each dog that comes to lie at that meal.
- A creature asleep whose data names an `asleep_sound_id` SHALL be heard `asleep_after_s` after it falls asleep and every `asleep_every_s` while it sleeps, at its `asleep_pitch`, by each peer near it. One already asleep when first seen SHALL first be heard `asleep_every_s` later.

#### Scenario: Solo, a crab under study
- **GIVEN** one offline player who stands still near a crab
- **WHEN** they watch it until its note is written
- **THEN** the pencil is heard three times and then `fresh_page`, once

#### Scenario: Solo, at a bench beside a crab
- **GIVEN** one offline player whose rope is being made at a bench, near a crab
- **WHEN** the note on the crab gets on meanwhile
- **THEN** no pencil is heard until the rope is done

#### Scenario: Solo, the hurricane from under a roof
- **GIVEN** one offline player who stands still in shelter while the hurricane blows
- **WHEN** its note gets on
- **THEN** the pencil is heard, with no animal in sight

#### Scenario: One sleeps and a friend is up
- **GIVEN** a player asleep near a crab while a friend is still up
- **WHEN** the night goes on at its own pace
- **THEN** no pencil is heard from the one who sleeps

#### Scenario: Solo, five crabs for the old crocodile
- **GIVEN** one offline player beside El Viejo
- **WHEN** they hand him five cooked crabs, one by one
- **THEN** a low `munch` is heard for each, then he snores every nine seconds, and no more once he wakes

#### Scenario: Solo, one that wants nothing
- **GIVEN** one offline player who has just driven El Viejo off
- **WHEN** they offer him a crab, and then set it down at once
- **THEN** no munch is heard

#### Scenario: Solo, the pack takes the fish
- **GIVEN** one offline player at night with a raw fish in hand
- **WHEN** a feral dog darts in and takes it
- **THEN** `munch` is heard from that dog as it stops to eat

#### Scenario: A guest feeds him
- **GIVEN** a host and a guest, both near El Viejo
- **WHEN** the guest hands him a crab, and later he falls asleep
- **THEN** the guest alone hears the munch, and both hear him snore

### Requirement: The album waits for the remark
When a kind of animal is seen for the first time and the player says something of it, `album_new` SHALL be heard `animal_after_s` later, and that SHALL be longer than the longest of those remarks takes to its last note. With nothing said it SHALL be heard at once. Another kind first seen meanwhile SHALL be the same one chime, `animal_after_s` after the last of the remarks, the libreta's page SHALL stay quiet as before, and whoever is down, dying or dead by then SHALL hear none.

#### Scenario: Solo, a first crab
- **GIVEN** one offline player who sees a crab for the first time
- **WHEN** they say so
- **THEN** their remark is heard at once and `album_new` after it, once

#### Scenario: Solo, a warning cuts in
- **GIVEN** one offline player who is speaking of their first hutía
- **WHEN** they see their first feral dog a second later and warn of it
- **THEN** `album_new` is heard once, after the warning

### Requirement: Florida is seen, and each shore has its side
- When the true lights come up on the last crossing, each peer aboard SHALL hear `look_out` once on that crossing, also if the host's word sets their clock back. A peer who joins with the lights already up SHALL NOT.
- `florida_lejos` and `neon_buzz` SHALL be heard from the side of the lane each shore is drawn over, seen from where the vessel is.

#### Scenario: Solo, after the false lights
- **GIVEN** one offline player on the last crossing who believes the false lights
- **WHEN** they paddle towards them
- **THEN** Florida, which was dead ahead, is heard from the other side

#### Scenario: Solo, any other crossing
- **GIVEN** one offline player on a crossing that is not the last
- **WHEN** they ride it to its end
- **THEN** neither `look_out` nor `florida_lejos` is heard from these lights

### Requirement: What has no room at sea is heard falling in
When something that did not fit in a rider's bag goes over the side, `drop_plop` SHALL be heard once as it lands in the water, from where it floats, a teammate's softer. Things of one rider's that land together SHALL be one plop. What a rider held as they fell in SHALL be one plop, `plop_after_s` after the fall and never before the splash it made, and what they threw over one as it lands. What floats already when a peer first sees the crossing SHALL NOT be heard. While a fish just landed on the stern line floats astern for lack of room, its line SHALL say so (`landed_over`) and not that it is aboard.

#### Scenario: Solo, a gift with a full bag
- **GIVEN** one offline player on the raft with no room in their bag
- **WHEN** they are given something
- **THEN** `drop_plop` is heard once, a moment later

#### Scenario: Solo, a fish with a full bag
- **GIVEN** one offline rider with a full bag who lands a fish on the stern line
- **WHEN** it goes over the side
- **THEN** the crossing's line says that it did not fit and floats astern, until it is taken out of the sea

#### Scenario: Two aboard
- **GIVEN** a host and a guest on one raft
- **WHEN** something of the guest's goes over the side
- **THEN** both hear one `drop_plop`, the host a softer one

### Requirement: A vessel nearly gone is heard
When what is left of the vessel this peer's player rides falls to `weak_share` of its whole, where its bar turns red, `hull_weary` SHALL be heard once, `weak_after_s` later, and again only after it was mended to more than `weak_rearm_share`. It SHALL NOT be heard for the blow that breaks the vessel, for one afloat again after a break, for one already so low when first seen, nor on a route with no hull. On a route with a board for each rider it SHALL be one's own board's. What carries the riders and is alive does not come apart: when its strength runs out it dives, and `big_splash` SHALL be heard in place of `raft_break` ("A living carrier dives").

#### Scenario: Solo, the last quarter
- **GIVEN** one offline player on a raft at 40 % of its planks
- **WHEN** a wave leaves it at 20 %
- **THEN** the blow is heard first and `hull_weary` after it, once, and not again at the next blow

#### Scenario: Solo, straight to pieces
- **GIVEN** one offline player on a raft at half of its planks
- **WHEN** one blow breaks it
- **THEN** `raft_break` is heard and `hull_weary` is not

#### Scenario: Solo, on La Vieja
- **GIVEN** one offline player on the turtle's back
- **WHEN** blow after blow leaves her with nothing
- **THEN** `hull_weary` is heard at her last quarter, and `big_splash` as she dives

### Requirement: One's own cut line is heard as its row says it
A guest SHALL hear `signal_gone` once when their own line is cut, one way or both, as the row on the screen shows it, and while the host's phone is away, when a window says it in place of the row. They SHALL hear `signal_back` once when the line has been good for `signal_good_s`. A line that comes and goes faster than that SHALL be one loss.

#### Scenario: Solo, no line at all
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Only the way to the host is cut
- **GIVEN** a guest who still hears from the host
- **WHEN** nothing they do gets there
- **THEN** `signal_gone` is heard once, and `signal_back` once when it does again

#### Scenario: The host takes a call
- **GIVEN** a guest in a run
- **WHEN** the host's phone goes to another app and comes back
- **THEN** `signal_gone` and then `signal_back` are heard, once each, with the window up and no row

### Requirement: A friend who swims is heard
While a teammate swims near this peer's player, the water's stroke SHALL be heard from them every `swim_stride_tiles` of their way, as they are drawn, `swim_db` under `friend_db`: about as loud as their steps. One who is drawn on their feet in the shallows SHALL be heard to wade in its place ("Wading is walked"). One who floats, dives, falls through the air, is dragged, down, dead or away SHALL NOT be heard to swim.

#### Scenario: Solo, nobody else in the water
- **GIVEN** one offline player who swims
- **WHEN** they cross a bay
- **THEN** only their own strokes are heard, as before

#### Scenario: A friend crosses beside
- **GIVEN** two players in the water
- **WHEN** one swims past the other
- **THEN** the other hears a stroke about every 1.2 tiles, and none while they float

### Requirement: Short tunes are in the key of what plays
- A one-shot that the bank marks as written in C (`in_c`) SHALL be played as many semitones off its own pitch as the `key_step` of the score heard most says. A score counts from `key_level` of its own level on. With no such score, or with the music's volume at nothing, the tune SHALL be played as it is. Any other one-shot SHALL keep its notes over any music.
- The marked ones SHALL be `album_new`, `use_done`, `feat_done`, `recipe_new`, `skill_up`, `favour_done`, `party_join`, `party_gone`, `promise_made`, `promise_kept`, `look_out`, `all_better`, `roast_ready`, `prize`, `prize_big`, `morale_down`, `back_up` and `lost_them`. No horn, bell or alarm SHALL be one.
- `key_step` SHALL be from -3 to 3. A check that needs no engine SHALL work it out of each score's text and SHALL fail, naming the number, when the bank says another. The bank SHALL say what is wrong with a loop marked as written in C and with a sound that is no score and has a step.
- What the service reports of a sound SHALL be the pitch it was asked for.
- Each peer goes by the music it hears. This writes nothing to the session, adds no synced property or RPC, draws none of the game's random numbers, and is the same solo and offline.

#### Scenario: Solo, a new animal while something is after them
- **GIVEN** one offline player with `music_danger` playing, whose step is 3
- **WHEN** an animal goes into the album for the first time
- **THEN** `album_new` is heard three semitones higher than its file, and no note of it rubs with the music

#### Scenario: Solo, no music
- **GIVEN** one offline player with the music's volume at nothing
- **WHEN** a skill goes up while something is after them
- **THEN** `skill_up` is heard at its own pitch

#### Scenario: Two friends, two musics
- **GIVEN** a host with the danger music on and a guest who hears the reef's tune
- **WHEN** a feat of the whole party is told
- **THEN** the host hears `feat_done` three semitones up, and the guest two down

#### Scenario: A new score with no number
- **GIVEN** a new score in D that goes round, with no `key_step` in the bank
- **WHEN** the tool's tests run
- **THEN** they fail, and say that it should be 2

### Requirement: What is heard all over a run fits its music as it is
The pick-up, `sea_open`, `sea_shut` and `night_near` SHALL be made of notes that the scale of the march (`music_patrol`) and that of the danger (`music_danger`) share, and SHALL NOT follow the key. Over the danger's second tune (`music_danger_mozambique`, in B minor) the C and the F of `sea_open` and `sea_shut` are outside the scale, and that is accepted. The pick-up SHALL NOT have the same two notes as `use_done`. A run of pick-ups SHALL be tuned no further off than a fifth of a semitone.

#### Scenario: Solo, a stick picked up with the patrol near
- **GIVEN** one offline player with the danger music on
- **WHEN** they pick up a stick
- **THEN** `pickup` is heard at its own pitch, within a fifth of a semitone, and it is D and G

### Requirement: The losing tune comes first and then its theme
- A summary that is to play `lost_tune`, over its scene or at the end of the telling, SHALL ask for its ending's theme when the tune's file is over, and not before. Every other summary SHALL ask for its theme as it comes up. With the effects' volume at nothing no summary SHALL play the tune or wait for it.
- The tune at the end of the telling SHALL NOT begin while a score that nobody asks for any more is still heard on its way out (the title's music behind the window that told of a dropped line, the music of a run just left).
- When a page or a window is opened over the summary before the tune has begun, the theme SHALL be asked for at that moment, and the tune SHALL NOT be heard any more.
- A summary that has gone, before the tune or during it, SHALL ask for no theme, and the tune of a run that still sounds, falling or bright, SHALL go out with it over `run_out_s`.
- Each peer has its own summary, and the same holds solo and offline.

#### Scenario: Solo, a lost run
- **GIVEN** one offline player whose death ends the run
- **WHEN** the summary has told what was won and `lost_tune` begins
- **THEN** no other music is playing, and `ending_lost` is asked for once, seven seconds later

#### Scenario: Solo, sent back
- **GIVEN** one offline player whose run ends with the scene of those who are sent back
- **WHEN** `lost_tune` falls over the scene at 2.4 s
- **THEN** `ending_devuelto` is asked for when it is over

#### Scenario: Solo, sent back once more
- **GIVEN** the same player, who knows the scene, leaves it after half a second and opens a page a second later
- **WHEN** the page opens
- **THEN** `ending_devuelto` is asked for at that moment, and `lost_tune` is not heard

#### Scenario: Solo, the effects turned off
- **GIVEN** one offline player with the effects' volume at nothing and the music's up
- **WHEN** their death ends the run and the summary comes up
- **THEN** `ending_lost` is asked for at once, and `lost_tune` never

#### Scenario: The line drops for a dead guest
- **GIVEN** a guest whose player is dead, and the title's music behind the window that tells them that the line dropped
- **WHEN** they go back and the summary of their run comes up
- **THEN** what they won is heard at once, and `lost_tune` when the title's music is gone

#### Scenario: Solo, out before it is over
- **GIVEN** one offline player whose summary is playing `lost_tune`
- **WHEN** they go back to the title
- **THEN** `ending_lost` is never asked for, and the tune is gone within a second and a half, under the title's music

#### Scenario: Solo, a landing
- **GIVEN** one offline player who lands
- **WHEN** the summary comes up
- **THEN** `landing_tune` and the ending's theme are asked for at once, as before

### Requirement: Whoever cannot come in is heard to knock
- As the host's lobby writes that somebody could not come in, whatever the reason, `knocked_id` SHALL be heard, no more than once every `knock_gap_s`, beside any press of that moment and in place of none.
- A guest's lobby, the title and a run SHALL make no such sound.
- This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: A friend with an older copy
- **GIVEN** a host in the lobby, and a friend with another version of the game
- **WHEN** the friend tries to join, and at once tries again
- **THEN** the host hears `tun_tun` once, and the friend hears `refuse` for each try

#### Scenario: Solo, nobody at the door
- **GIVEN** one offline player at the title, and later in a run
- **WHEN** they play
- **THEN** no knock is ever heard

### Requirement: What a friend puts in a build is heard
- As a build, or a job on the raft, holds more than a look ago and this peer's own player did not just put it in (`own_fed_s`), `set_down_id` SHALL be heard from it, `mate_db` softer than one's own, and no more than once every `fed_gap_s`. On a guest it SHALL wait `fed_after_s`, in which the host says whose it was.
- What one's own press puts in SHALL be heard once, at the press's answer.
- What a friend opens a job on the raft with SHALL be heard. What a build held when this peer first saw it, or first heard of it from the host, SHALL NOT, nor what a raft's job held for whoever came less than `settle_s` ago, nor a build whose share changes with the number of players.

#### Scenario: Three logs of a friend's
- **GIVEN** a player beside the raft's site
- **WHEN** a friend puts in three logs in one moment
- **THEN** `put_down` is heard once, softer than one's own

#### Scenario: A host and a guest
- **GIVEN** a host and a guest at the raft with a mend open
- **WHEN** the guest puts in the rope and then the host the log
- **THEN** each hears `put_down` twice, once as their own and once as a friend's

#### Scenario: Whoever comes later
- **GIVEN** a mend with a rope in it already
- **WHEN** a guest joins, and later the host puts in a log
- **THEN** the guest hears nothing for the rope and `put_down` once for the log

#### Scenario: Solo, one's own wood
- **GIVEN** one offline player with four logs beside the raft's site
- **WHEN** they press once
- **THEN** `put_down` is heard once, and nothing after it

### Requirement: A heavy find goes in with its weight
- As a heavy find goes in a build or a job on the raft, out of somebody's hands or off the ground, `drop_id` SHALL be heard once by each peer near it, whoever brought it. Neither `set_down_id` nor a second `drop_id` SHALL be heard for it, nor for what goes in with it. A heavy find that a raft takes aboard is heard by "The heavy find is heard going aboard".
- As a boatman takes a heavy find for his motor (npcs-dialogue "The boatman's dead motor"), out of somebody's hands or off the ground, `drop_id` SHALL be heard once from the find by each peer near it, unless his motor runs with it: then the motor's own catch is what is heard. What was his before this peer came SHALL make no sound.

#### Scenario: Solo, a motor off the ground
- **GIVEN** one offline player with two ropes, a motor by the raft and the motor's job open
- **WHEN** they press once
- **THEN** `heavy_drop` is heard once, and no `put_down`

#### Scenario: Solo, a motor in hands
- **GIVEN** one offline player who drags a motor up to its job
- **WHEN** it goes in
- **THEN** `heavy_drop` is heard once, and no `put_down`

#### Scenario: A guest brings it
- **GIVEN** a host and a guest at the raft, the motor in the guest's hands
- **WHEN** it goes in
- **THEN** each of the two hears `heavy_drop` once, and nothing else

#### Scenario: Solo, a motor for Yoyo
- **GIVEN** one offline player who has met Yoyo and left a wreck motor beside him
- **WHEN** they hold interact on him
- **THEN** the motor is gone and `heavy_drop` is heard once

#### Scenario: Out of a friend's hands
- **GIVEN** a host and a guest beside Yoyo, the motor in the guest's hands
- **WHEN** the host gives him the parts
- **THEN** each of the two hears `heavy_drop` once

### Requirement: A heart beats as life runs out
For the body whose meters the HUD shows, `heart_id` SHALL be heard at breaths of the red edge (every `brink_breath_s`, in the listener's own time), over the bank's level by the number given here. The same with "Reducir destellos".
- While something goes on taking Salud, so fast that at that pace nothing would be left within `heart_left_s`: every `heart_far_breaths` breaths at `heart_far_db` while Salud is over `brink_at`, and at every breath from there down, from the first to the second number of `heart_db` the less is left. What a blow takes SHALL NOT count for the pace.
- While Salud is at `brink_at` or under and nothing takes the rest that fast: `heart_rest_beats` beats at `heart_rest_db`, the first at least `heart_rest_after_s` after it came down there, and then none until it was over `heart_rearm_above` and came down again.
- None within `heart_after_s` of a cue of the drain itself, of the moment Salud comes down to `brink_at`, or of a sound in `heart_waits_for`. None from a body that is down, on its last stand or dead. How a body is when it is first shown SHALL NOT be news.
- A drain the heart tells of SHALL NOT have the cue `hurt_drain` as well, and the soft beats SHALL NOT keep that cue from a drain ("A loss that goes on is not an alarm clock").
- On a small speaker, as `tools/audio/mix.json` measures one, each beat SHALL be at least as loud as a world cue must be there, and with nothing left as an alarm must.

This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, dying of thirst
- **GIVEN** one offline player with no water left in them and 45 Salud
- **WHEN** it falls to nothing
- **THEN** 6 to 12 beats are heard, none within `heart_after_s` of `health_low`, each at least as loud as the last from 25 down, and none after they fall

#### Scenario: Solo, a drink in time
- **GIVEN** one offline player at 17 Salud whose heart is heard
- **WHEN** they drink
- **THEN** a second later the heart is no longer heard, though the edges stay red

#### Scenario: Solo, hurt and safe
- **GIVEN** one offline player whom a shark leaves at 20 Salud
- **WHEN** ten minutes pass with nothing else taking it
- **THEN** three soft beats are heard in the first seconds and none after

#### Scenario: Solo, pinched on an empty stomach
- **GIVEN** one offline player at 60 Salud with nothing to eat
- **WHEN** a crab takes 30 of it in three pinches
- **THEN** no beat is heard, for what hunger takes leaves them two minutes

#### Scenario: Solo, an empty stomach
- **GIVEN** one offline player at 24 Salud with nothing to eat
- **WHEN** a minute of hunger takes 12 of it
- **THEN** no beat is heard for the hunger, which leaves them another minute

#### Scenario: A host and a guest
- **GIVEN** a guest dying of thirst and a host who is well
- **THEN** the guest hears the heart and the host does not

#### Scenario: Whoever watches
- **GIVEN** a dead player who watches a teammate
- **WHEN** the teammate's life runs out
- **THEN** the dead player hears that heart

### Requirement: The three newest places answer
Each choice of `la_que_no_salio` SHALL be heard as `take_apart`, each of `la_maleta` as `chest_open`, and the flares and the camping kit of `la_capsula` as `find_box`, as "A set piece answers" says. The letters of `la_capsula` SHALL name no sound, for the Ánimo they give is heard already. The storyteller's card that tells what came of a choice SHALL NOT be heard beside the sound of the choice, here or at any other place, nor beside the Ánimo it gives (`card_spoken_for`).

#### Scenario: Solo, the raft that never sailed
- **GIVEN** one offline player at the raft
- **WHEN** they take the sail
- **THEN** `take_apart` is heard once, from the raft, and `card_in` is not

#### Scenario: Solo, the suitcase
- **GIVEN** one offline player at the suitcase
- **WHEN** they take the suero
- **THEN** `chest_open` is heard once, from the suitcase, and nothing else for it

#### Scenario: Solo, the letters
- **GIVEN** one offline player at the capsule, low in Ánimo
- **WHEN** they read the letters
- **THEN** `morale_up` is heard, once, and no sound of the capsule or of the card

#### Scenario: A guest chooses
- **GIVEN** a host and a guest beside the suitcase
- **WHEN** the guest chooses
- **THEN** both hear it open, once

### Requirement: A boat tied, mended or lost is told apart from a net cut
As a route's carrier is freed, each peer SHALL hear from it, once: `carrier_tied_id` when it is one tied down against the hurricane (`storm_tie`), `repair_step_id` when its care is a repair, and `carrier_freed_id` otherwise. When the hurricane takes a carrier that was not tied, each peer SHALL hear `washed_off_id` from where it was, `carrier_lost_after_s` later: longer than the bank keeps one sound from coming twice, for the camp goes with it, and shorter than the card that tells of the boat waits (`card_wait_s`). One that leaves with its riders or by itself SHALL NOT be heard as lost. What a peer is told of a carrier in its first `care_settle_s` there SHALL be silent.

#### Scenario: Solo, the knot holds
- **GIVEN** one offline player on the storm key
- **WHEN** they tie the family's boat down
- **THEN** `rope_tight` is heard, and `net_cut` is not

#### Scenario: Solo, the boat is lost
- **GIVEN** one offline player who left the boat loose
- **WHEN** the hurricane comes in
- **THEN** `washed_off` is heard from the shore it was on, and `card_in` is not

#### Scenario: Solo, the boat and the camp
- **GIVEN** one offline player with a rain catcher and the boat left loose
- **WHEN** the hurricane takes both at once
- **THEN** `washed_off` is heard twice, once from each

#### Scenario: Solo, the turtle and the skiff
- **GIVEN** one offline player who cuts the turtle's net, and later bails out the skiff
- **THEN** `net_cut` is heard for the first and `care_done` for the second

#### Scenario: Back to no boat
- **GIVEN** a guest who dropped after the storm took the boat
- **WHEN** they come back
- **THEN** they hear nothing of it

### Requirement: Under a roof the rain is further away
While the ears of a peer's player are on an island under a roof or inside a house, where the rain is drawn thinner too, the rain bed SHALL be at `rain_indoors` and the wind at `wind_indoors` of the level the weather asks for. The loops' own fades SHALL carry the change. A pit SHALL NOT count, nor SHALL anything on a crossing. Thunder SHALL be heard whole.

#### Scenario: Solo, in and out of the hut
- **GIVEN** one offline player out in a squall
- **WHEN** they go into the hut and come out again
- **THEN** the rain and the wind sink, not to nothing, and come back whole, slowly both times

#### Scenario: Solo, on the raft
- **GIVEN** one offline player on a crossing in a squall
- **THEN** the rain is as loud as before, wherever they stand

#### Scenario: Two in the rain
- **GIVEN** a guest under a roof and a host three tiles away in the open
- **THEN** the rain is further away for the guest alone
- **AND** a dead player who watches the guest hears it as the guest does

### Requirement: A landing says one thing at a time
What a landing brings SHALL be heard in turn on each peer: `arrival` as the vessel lands, `act_change` once the shell's fade no longer covers the picture and the name of the act is up, and `skill_up` for a level that the landing gave its player `skill_after_act_s` after that name came up, or as the picture is clear when there is no new act. `skill_after_act_s` SHALL be shorter than the time the name is shown. A level won with nothing over the screen SHALL be heard on the next frame, or `skill_after_act_s` after the name of a new act came up while that name is shown. A level still waiting as its player falls or dies, or as the run ends, SHALL NOT be heard. A page that the libreta writes under that screen SHALL NOT sound over `arrival`: one whose words the screen shows is read there and SHALL NOT be heard, and any other SHALL wait until the picture is clear ("What goes right is heard"). The landing that ends the run SHALL have only its own `landing_tune`: whoever lives to see it SHALL hear neither `arrival` nor `skill_up`. A dead player has no tune for it, and SHALL hear the `arrival` of whoever they watch land. This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a new act and a level
- **GIVEN** one offline player whose crossing leads to the first island of an act and gives them a level
- **WHEN** they land
- **THEN** `arrival` is heard under the dark, then `act_change` with the picture, then `skill_up` three seconds later, once each

#### Scenario: Solo, a level and no new act
- **GIVEN** one offline player whose crossing leads to another island of the same act and gives them a level
- **WHEN** they land
- **THEN** `arrival` is heard, and `skill_up` as the picture is clear

#### Scenario: Solo, a landing and no other news
- **GIVEN** one offline player whose crossing leads to another island of the same act and gives them no level, and whose libreta writes its page of the island under the dark
- **WHEN** they land and read it there
- **THEN** `arrival` is heard, and nothing else

#### Scenario: Solo, a page that nobody could read
- **GIVEN** one offline player whose libreta writes a page under a dark that does not show its words
- **WHEN** the picture is clear
- **THEN** `fresh_page` is heard once, and not before; or `skill_up` in its place when a level came under the same dark

#### Scenario: Solo, the landing that wins
- **GIVEN** one offline player on the last crossing, one landing short of a level
- **WHEN** they land
- **THEN** `landing_tune` is heard, and neither `arrival` nor `skill_up`

#### Scenario: Solo, at the bench
- **GIVEN** one offline player who works at the bench
- **WHEN** the work gives them a level
- **THEN** `skill_up` is heard at once

#### Scenario: A friend lands first on the last shore
- **GIVEN** a party on two vessels on the last crossing
- **WHEN** the first of them lands and the run goes on
- **THEN** whoever landed hears `arrival`

#### Scenario: A friend who died sees it won
- **GIVEN** a party on its last crossing, and a dead player who watches the friend at sea
- **WHEN** the friend lands and the run ends
- **THEN** the friend hears `landing_tune` alone, and whoever died hears `arrival` alone

### Requirement: The march and the conga go on where they were
The bank SHALL be able to say of a loop how many seconds it keeps its place (`keeps_place_s`). Such a loop that has faded out SHALL wait where it was for that long, and when it is asked for again in that time it SHALL go on from there. After that time its place SHALL be lost, and whichever of them is asked for next ("The danger has two tunes") SHALL start from its first bar. While it waits it SHALL count as not playing. When the loops are stopped, as they are at the end of a run, nobody's place SHALL be kept. All the danger's tunes, the hunt and all the patrol's marches SHALL keep theirs. The calm tunes and the radio's programmes SHALL NOT, for somebody counts their length from the first bar. A tune of the sea that waits under a danger is still asked for, and so needs no such number ("The sea keeps its tune").

#### Scenario: Solo, away for less than a minute
- **GIVEN** one offline player who has heard a march for ten seconds
- **WHEN** it is gone for forty seconds and comes back
- **THEN** it goes on from its tenth second

#### Scenario: Solo, away for longer
- **GIVEN** the same player
- **WHEN** it is gone for ninety seconds and the boat comes back
- **THEN** the other march starts from its first bar

#### Scenario: The run ends
- **GIVEN** a march that waits where it was
- **WHEN** the run's loops are stopped, and a new run asks for it
- **THEN** it starts from its first bar

### Requirement: A danger that is far eases
A threat of the island's kind farther than `ease_beyond_tiles` from this peer's player SHALL be far, but not while a boat's light is on that player in plain view, and every other threat near. After `ease_after_s` of a tune of the danger with nothing near, it SHALL be asked down to `ease_level` of its level over `ease_over_s`, and SHALL still have its turn, whichever tune has it by then. A near threat SHALL bring it back in full at once. The hunt SHALL NOT ease, and the seconds in which it plays SHALL NOT count. Each peer SHALL count its own.

#### Scenario: Solo, a search on the other side of the cay
- **GIVEN** one offline player on an island where a soldier has searched, thirty tiles from them, for longer than `ease_after_s` and `ease_over_s`
- **WHEN** the soldier comes within `ease_beyond_tiles`
- **THEN** the hunt, which never eased, is at its level as before

#### Scenario: Solo, a raid on the other side of the cay
- **GIVEN** one offline player on an island where a raid has marched, thirty tiles from them, for longer than `ease_after_s` and `ease_over_s`
- **WHEN** a raider comes within `ease_beyond_tiles`
- **THEN** the danger's tune, which was at half of its level, is at its level again

#### Scenario: Two friends
- **GIVEN** two players on one island and a raider that marches beside one of them, far from the other
- **WHEN** that has lasted longer than `ease_after_s` and `ease_over_s`
- **THEN** whoever has it beside them hears the danger in full, and the other at half

### Requirement: A fall is heard as the body reaches the water
- The splash of a player who falls into the water SHALL be heard by each peer as its own drawing of that player goes through the water, and not as the fall begins. When no such drawing comes, it SHALL be heard `splash_late_s` after the fall began, which SHALL be longer than the longest drawn fall. Each fall SHALL be heard once.
- Whoever is aboard again before they reached the water SHALL make no splash.
- Off a crossing, `fall_in` SHALL be heard for whoever goes off a cliff into the sea, a teammate's softer. Whoever steps in off a rock, a dock or the sand makes none, and nothing SHALL splash for a fall that puts a player down or kills them.
- Whoever goes over an edge with the dive held SHALL be heard to splash as anybody else, once, and no `dive_under` with it. One who steps in off a rock with it held is heard to dive.

#### Scenario: Solo, off the raft
- **GIVEN** one offline player on a raft
- **WHEN** they are thrown into the water
- **THEN** nothing is heard while they are in the air, and one `fall_in` in the frame in which they are seen to go through the water

#### Scenario: Solo, off a cliff
- **GIVEN** one offline player who runs over the edge of a cliff
- **WHEN** they fall into the sea
- **THEN** one `fall_in` is heard as they reach it, and none when they walk into it from a rock or from the sand

#### Scenario: Solo, over the edge with crouch held
- **GIVEN** one offline player with breath to dive who crouches at the edge of a cliff
- **WHEN** they go over it into the sea with crouch held
- **THEN** one `fall_in` is heard as they are seen to reach the water, and no `dive_under`

#### Scenario: Solo, a fall that is not drawn
- **GIVEN** one offline player whose figure shows no fall
- **WHEN** they go into the water
- **THEN** one `fall_in` is heard 0.6 s later

#### Scenario: Two aboard
- **GIVEN** a host and a guest on one raft
- **WHEN** the guest falls in
- **THEN** each of the two hears one splash, as their own screen shows it, the host a softer one

### Requirement: Wading is walked
Whoever is drawn on their feet in the water SHALL be heard to walk in it: `step_wading_sound_id` for each stride of a walker, one foot and then the other, for this peer's own player and, softer, for a teammate near. One who stands still there SHALL make no step and no stroke. Strokes SHALL be heard only from whoever is drawn swimming, or has no figure. What a patrol, a creature or a guard hears SHALL be the movement's noise as before, whatever is drawn.

#### Scenario: Solo, along the beach
- **GIVEN** one offline player with the water to their knees
- **WHEN** they walk ten tiles along the shore
- **THEN** wet steps are heard, one for each stride, and no stroke

#### Scenario: Solo, out of their depth
- **GIVEN** that player
- **WHEN** they go on until they swim
- **THEN** strokes are heard and no step

#### Scenario: A friend by the shore
- **GIVEN** a guest on the beach and the host in the shallows beside them
- **WHEN** the host walks along the shore
- **THEN** the guest hears the host's wet steps, softer than the host does

### Requirement: What is slapped down or thrown is heard to land when it is seen to
- While a game of dominoes is drawn near this peer's player, its voice SHALL be heard once for each tile that is slapped down, as it is, and not between them. The washing of the tiles SHALL make no sound.
- The thump inside `flare_throw` SHALL begin within 0.05 s of the end of the flare's drawn flight (`FlareLook.FLIGHT_S`).
- A thing thrown over the side of a vessel, and one that had no room in a bag there, SHALL be heard with `drop_plop` as its drawn flight ends (`AdriftPoint.FLY_S`), from where it floats, a teammate's softer. Two of one player's that land together SHALL be one plop. What is taken before it lands SHALL not be heard.

#### Scenario: Solo, a hand of dominoes
- **GIVEN** one offline player at the table with a companion
- **WHEN** they play a whole line and wash the tiles
- **THEN** `ficha_domino` is heard as many times as a tile is slapped down, each time in that frame

#### Scenario: Solo, a rope over the side
- **GIVEN** one offline player on a raft
- **WHEN** they throw a rope over
- **THEN** one `drop_plop` is heard as it falls into the water, from the side it floats on

#### Scenario: Caught in the air
- **GIVEN** something of a rider's on its way over the side
- **WHEN** it is taken before it lands
- **THEN** no plop is heard

### Requirement: The danger has two tunes
The danger and the patrol SHALL each have a list of tunes in the tuning, and SHALL ask for one of them at a time. Which one a run begins with SHALL be chosen by this peer's own dice, never the game's. Asked for again while the audio service still keeps its place (`keeps_place_s`), the same tune SHALL go on where it was. Asked for once that place is lost, the next one SHALL come in. A tune that has been heard for as long as it lasts SHALL give way to the next, however long the danger or the patrol stays: the two SHALL cross over that seam by their fades, never both in full and with no silence between them. Only the seconds in which a tune is heard SHALL count, so one that waits, or stands under another's turn, does not grow old. Nobody asks for the danger's tunes, the hunt or the marches while a boss's music plays, so a fight is to them what a calm is. The tunes of one list SHALL have the same bus, turn, fade and `keeps_place_s`. This SHALL work the same with exactly one player, offline, and SHALL read only what the peer already holds: nothing written to the session, no synced property and no RPC.

#### Scenario: Solo, the same danger again
- **GIVEN** one offline player whose danger has been over for half a minute
- **WHEN** a danger begins
- **THEN** the same tune goes on from where it was

#### Scenario: Solo, another danger
- **GIVEN** one offline player whose danger has been over for longer than a tune keeps its place
- **WHEN** a danger begins
- **THEN** the other tune is asked for

#### Scenario: Solo, a danger that does not end
- **GIVEN** one offline player with a danger that lasts five minutes
- **WHEN** each tune has gone round once
- **THEN** the other one comes in over its end, and the levels of the two always add up to one

#### Scenario: Solo, a short fight
- **GIVEN** one offline player whose danger tune has been heard for twenty seconds
- **WHEN** a boss's bar shows for forty seconds and goes, and the danger is still on
- **THEN** the same tune goes on from where it was, and gives way to the other only when it has come round

#### Scenario: Solo, a long fight
- **GIVEN** the same player
- **WHEN** a boss's bar shows for three minutes and goes, and the danger is still on
- **THEN** the other tune is asked for, from its first bar

#### Scenario: Solo, a run begins
- **GIVEN** one offline player
- **WHEN** many runs begin
- **THEN** each tune of the danger and each march is the first in some of them, and the game's random numbers come out as they would have

### Requirement: People who look are heard on tiptoe
While the danger state is on and nothing is after anybody, the hunt (`hunt_id`) SHALL be asked for in place of the danger's tune, at `hunt_level`. A threat in a state that the tuning lists as a search (`search_states`: a boat that searches, soldiers who search, comb a point or walk to one) is after nobody. A threat that has somebody in sight (`sight_states`: a boat whose light is on a player, a chase) SHALL count as after somebody only within `ease_beyond_tiles` of this peer's player, and `ease_beyond_tiles` SHALL be more than any guard keeps anybody in sight from. Every other threat SHALL count as after somebody. A boat's light that is on this peer's player in plain view (by the boat's synced light, beam and vigilance) SHALL count as after somebody, whatever the boat is at. While the guards hold a player who can still be freed, alive and connected, something SHALL be after somebody for every peer, and so it SHALL be for a player they hold in any way. None of these SHALL be a threat by itself. When something is after somebody the danger's tune SHALL take the hunt's place at once, and the hunt SHALL come back only after `hunt_after_s` with nothing after anybody. With no threat left, what plays SHALL go on until the danger is over. The hunt SHALL have the turn of the danger's tunes and keep its place as they do, SHALL NOT be asked for less when the search is far, and SHALL be silent under a boss. The states and the numbers SHALL be data. This SHALL work the same with exactly one player, offline, and each peer SHALL work out its own from what it already holds.

#### Scenario: Solo, a squad in the bushes
- **GIVEN** one offline player who hides while soldiers search the island
- **WHEN** the search lasts two minutes
- **THEN** the hunt is heard at its level, and neither the danger's tunes nor the march

#### Scenario: Solo, seen
- **GIVEN** one offline player who hears the hunt
- **WHEN** a soldier within `ease_beyond_tiles` chases
- **THEN** a tune of the danger is asked for in full on the same frame, and the hunt at 0

#### Scenario: Solo, lost and found again
- **GIVEN** one offline player and a soldier who has them in sight for a second, loses them for seven and finds them again
- **WHEN** that happens three times
- **THEN** the danger's tune plays all the while

#### Scenario: Solo, a crab in the middle of it
- **GIVEN** one offline player who hears the hunt
- **WHEN** a crab goes for them
- **THEN** a tune of the danger is asked for at once

#### Scenario: A friend is chased, far off
- **GIVEN** a host and a guest forty tiles apart, and a soldier who chases the guest
- **WHEN** each works out its music
- **THEN** the guest hears a tune of the danger and the host the hunt

#### Scenario: A friend is taken away
- **GIVEN** the same two, and a soldier who walks the host to the boat
- **WHEN** the guest, forty tiles off, works out its music
- **THEN** it is a tune of the danger, for there is somebody to help

#### Scenario: A friend sits in the dinghy
- **GIVEN** the same two, the host seated in the dinghy and the soldier back at his search
- **WHEN** longer than `hunt_after_s` has gone by
- **THEN** both still hear a tune of the danger, the guest because the host can be freed and the host because nobody looks for them; and the hunt comes `hunt_after_s` after the host is free

#### Scenario: Solo, hauled aboard
- **GIVEN** one offline player whom a boat has hauled out of the water, and which searches on
- **WHEN** longer than `hunt_after_s` has gone by
- **THEN** a tune of the danger is still asked for, and never the hunt

#### Scenario: Solo, in the light of a docked boat
- **GIVEN** one offline player in plain view at night, a squad ashore that searches far from them, and its boat that holds its light on them
- **WHEN** the light has been on them for a minute and a half
- **THEN** a tune of the danger has been asked for in full since the light came on them, and the hunt comes `hunt_after_s` after they hide or the light turns away

#### Scenario: A light on a friend
- **GIVEN** a host and a guest forty tiles apart, a squad that searches, and its docked boat with its light on the guest
- **WHEN** each works out its music
- **THEN** the guest hears a tune of the danger and the host the hunt

### Requirement: The patrol has two marches
The patrol's marches SHALL take turns as the danger's tunes do ("The danger has two tunes"). Two boats at a time SHALL be one march.

#### Scenario: Solo, the boat comes round
- **GIVEN** one offline player who has heard a boat go by with one march
- **WHEN** it comes back after longer than a march keeps its place
- **THEN** it comes with the other march

#### Scenario: Solo, two boats
- **GIVEN** one offline player on an island with two boats, now one and now the other the nearer
- **WHEN** they stay for two minutes and a half
- **THEN** the march changes only as each has gone round once

### Requirement: The first beach has two mornings
An island by day that has more than one tune of its own SHALL open with one of them by turns, and the others SHALL be among those that follow. The lists of the sea, of the night and of a squall SHALL take the same turn at the first tune that a run asks of them, and go on from there ("The sea and the night have tunes in turn"). The turn SHALL be the number that the run has, or will have, in the log of this peer's own profile, which SHALL only be read. So each run that is counted SHALL turn it, and one that is not SHALL NOT: a run given up on the first island with the player alive, and a run left for later. A run that was counted as it stood and goes on SHALL keep its number, and so its order. A new run with the same seed SHALL be another run. Each peer SHALL go by its own profile. Where a tune was stopped before `heard_after_s` it SHALL still be the one that opens.

#### Scenario: Solo, three runs
- **GIVEN** one offline player on a new install
- **WHEN** they play three runs
- **THEN** the first island opens with `tune_sandbar`, then with `tune_sandbar_tres`, then with `tune_sandbar`

#### Scenario: Solo, a run hardly begun
- **GIVEN** one offline player on a new install who gives up their run on the first island
- **WHEN** they begin another
- **THEN** it opens with `tune_sandbar` too, for the first was not counted

#### Scenario: Solo, a run left for later
- **GIVEN** one offline player who left a run that opened with `tune_sandbar_tres`
- **WHEN** they go on with it, and no other run was counted meanwhile
- **THEN** its first island still opens with `tune_sandbar_tres`, and the next run with `tune_sandbar`

#### Scenario: Solo, cut in its first bars
- **GIVEN** one offline player whose run has opened with five seconds of `tune_sandbar_tres`
- **WHEN** a danger takes the turn and goes
- **THEN** `tune_sandbar_tres` is the next

#### Scenario: Two friends with different years behind them
- **GIVEN** a host in their first run and a guest in their second
- **WHEN** the run opens
- **THEN** the host hears `tune_sandbar` and the guest `tune_sandbar_tres`

#### Scenario: A guest who comes back
- **GIVEN** a guest whose host was lost, so that the run was counted as it stood
- **WHEN** they are in that run again
- **THEN** it has the number it had

### Requirement: The patrol left behind is not heard at sea
- While the player this peer hears with has left the island by a route, or waits on the next shore, no patrol boat of that island SHALL be heard: neither its motor, whatever loop it has, nor its horizon warning, nor what it calls out, nor the sea that opens or shuts.
- What the boats call meanwhile SHALL be read and dropped, so that nothing of it is heard at the landing.
- Whoever the squad rowed out is aboard one of those boats and SHALL hear it go ("A friend rowed off is no all-clear"), also while they watch a friend who is at sea. Of the rest of what the boats do they SHALL hear what the friend they watch hears ("Whoever watches hears"), and with nobody to watch the motor and the calls, and no landing's steps. Whoever the cutter took at sea is aboard none.
- Each peer SHALL decide for its own ears: a dead player hears what the teammate they watch would, and one who walks as a crab hears the boats of the island, what they call and their landings from where the crab is, though the teammate they watched has left. Of a cutter that meets that teammate they hear nothing ("A crab has the music of the beach"). The steps of a landing (`PatrolCues`) SHALL go by the same rule. It writes nothing to the session, adds no synced property or RPC, and is the same solo and offline.

#### Scenario: Solo, out to sea
- **GIVEN** one offline player who launches the raft while a boat is in its horizon warning
- **WHEN** the crossing runs with no cutter
- **THEN** `patrol_motor` and `jetski_motor` stay at 0 all the way

#### Scenario: Solo, the cutter
- **GIVEN** the same player on the crossing that meets the cutter
- **WHEN** the cutter is called
- **THEN** `patrol_motor` rises from silence as the cutter's and from its side

#### Scenario: Solo, ashore again
- **GIVEN** a boat that called out three times while the player was off the island
- **WHEN** they are on the island again
- **THEN** none of the three is heard, and the next one is

#### Scenario: One rides and one stays
- **GIVEN** a host ashore and a guest who left on the raft, or the other way about
- **WHEN** a boat is in its horizon warning
- **THEN** the one ashore hears it swell, and the one at sea nothing

#### Scenario: Solo, an all-clear called at the last
- **GIVEN** one offline player at sea, and a boat of the island that calls out that all is clear
- **WHEN** they land before `one_moment_s` is over
- **THEN** `patrol_calm` does not play

#### Scenario: Rowed off, with a friend at sea
- **GIVEN** three players, one at sea on the raft, one rowed out by the squad, who watches the one at sea
- **WHEN** the boat goes on its way
- **THEN** the one aboard hears `rowed_off` once, no motor of the island's, and nothing when the third is rowed off later

#### Scenario: A crab whose friend sailed
- **GIVEN** three players: one dead who watched a second, and a third who stays ashore
- **WHEN** the second leaves on the raft, and the dead one walks as a crab beside the third
- **THEN** the crab's player hears the boats of the island, what they call and their landings, from where the crab is

### Requirement: What the sea warns of is not only a noise
The sea, the wind and the rain are noise. The big wave, the leak and the sticks (`swell_call`, `leak_run`, `palos_cerca`) SHALL have tones in their recipes that are, over 200 Hz, at least 3 dB above their own noise, and the loudest tone of `swell_call` SHALL climb an octave or more. The sound tool's tests SHALL fail when one does not.

#### Scenario: Solo, the big wave
- **GIVEN** one offline player at the paddle in a squall
- **WHEN** a big wave is called
- **THEN** besides the hiss that rises, a tone is heard to climb, and the water in a leak is heard to bubble

#### Scenario: A recipe goes back to noise
- **GIVEN** `swell_call` without its climbing tone, or with one that falls or stands still
- **WHEN** the sound tool's tests run
- **THEN** they fail

### Requirement: A rope is heard to tighten
- Each pull of a rope SHALL be heard at a pitch between `haul_slack_pitch` and `haul_tight_pitch`, as far up as the rope is tight, so that no pull of a rope that is only pulled is heard lower than the one before: what the bank moves a pull by chance (`pitch_spread`) SHALL be less than the least that it climbs from one pull to the next while nobody lets go.
- With hands on more than one rope the listener's own SHALL be heard as it is, or else the first of them, and any other `haul_other_db` softer. Each rope SHALL count its own repeats, so that none hides another, and SHALL keep to one of the sound's takes.

#### Scenario: Solo, one rope to the end
- **GIVEN** one offline player on a raft whose ropes are slack
- **WHEN** they pull one until it is made fast
- **THEN** each pull is higher than the one before, the last is a hair under `haul_tight_pitch`, and then comes the knot

#### Scenario: Solo, let go and taken again
- **GIVEN** a rope pulled half way and let go
- **WHEN** the player takes hold of it again
- **THEN** it goes on from the pitch it had, and another rope begins from the bottom

#### Scenario: Two ropes
- **GIVEN** a guest with their hands on one rope, and the host on another
- **WHEN** both pull
- **THEN** each hears both, and their own in front

### Requirement: A press that gets a no is heard
- When the notice row answers a press of this peer's own player with a refusal (the ground or the water will not have what they would set up, or they are too tired to dive), `no_id` SHALL be heard with it. A press that is told nothing SHALL make no sound.
- `no_id` SHALL be heard too for a press on what does nothing now: a prompt listed in `idle_prompts`, a structure that shows only what it waits for, and an animal that takes no notice of that player. A bucket that comes up before the hold on it is over SHALL be no such thing.
- However many of these presses are refused, and by whichever of the two (the row or the thing), `no_id` SHALL be heard at most once every `no_gap_s`.
- What a dead player, or one who waits alive on the next shore, asks for (to point, to warn, to nudge, and a warning with a crab's claws) and does not get shown within `asked_wait_s` SHALL be heard by that player as `no_id`, `asked_no_db` softer, and by nobody else. What else a crab does SHALL NOT be.
- A press on a choice of a set piece that asks for what the player has not got, and one that asks a trader with nothing in hand, SHALL be heard as `refuse` and not as a press, once for each press.
- This and the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, on the tide's sand
- **GIVEN** one offline player with a jug in hand and a sheet of nylon, on sand that the tide covers
- **WHEN** they press three times within a second
- **THEN** the row says that the tide comes up here, and `refuse` is heard once
- **AND** a press that sets something up makes no such sound

#### Scenario: Solo, an empty drying line
- **GIVEN** one offline player with empty hands beside a drying line with nothing on it
- **WHEN** they press
- **THEN** `refuse` is heard, and with a raw fish in hand it is not

#### Scenario: Solo, two noes at once
- **GIVEN** one offline player worn out over the deep, with a sheet of nylon in hand and a jug
- **WHEN** they press, and crouch to dive within the same second
- **THEN** the row says that a still goes on dry land and then that they are too tired to go under, and `refuse` is heard once

#### Scenario: Solo, no dead to ask
- **GIVEN** one offline player
- **WHEN** they play a run and die
- **THEN** nothing is asked for from beyond, and no `refuse` is heard for it

#### Scenario: A guest asks too soon
- **GIVEN** a dead guest whose mark everybody has just seen
- **WHEN** they point again at once
- **THEN** half a second later the guest hears `refuse`, softer than a living player's, and the host hears nothing

#### Scenario: A crab snaps at nothing
- **GIVEN** a dead player who walks as a crab, with no threat near
- **WHEN** they put up their claws to warn
- **THEN** they hear `refuse` half a second later, and with a threat there they do not

### Requirement: The last strength in the water is heard
- While its own player is in the water of a crossing, a peer SHALL hear `winded_id` once as the strength they have left falls to `drown_lead_s` seconds, the same number the row on the screen goes by, and once more each time they are in the water again. It SHALL NOT come within `splash_s` of their falling in. It SHALL go before every warning that waits its turn, and SHALL NOT be heard any more once they are out, down or afloat without strength.
- In the water of a crossing, and for `splash_s` after it, `tired_id` SHALL NOT be heard. Whoever is still worn out after that SHALL hear it by its own rules, and not over the dark screen of a landing.
- Whoever joins a run, or comes back to one, in the water with less than `drown_lead_s` left SHALL hear `winded_id` as soon as `settle_s` is over. How tired they were before they came SHALL make no sound.
- Whoever floats without strength (a life vest), or is down or dead, SHALL hear neither. No friend SHALL hear another's.

#### Scenario: Solo, down to the last drop
- **GIVEN** one offline player who falls off the raft with all their strength
- **WHEN** they swim until it is gone
- **THEN** `out_of_breath` is heard once, eight seconds before the end, and no `tired_low`

#### Scenario: Solo, in again
- **GIVEN** that player back aboard and rested
- **WHEN** they fall in once more and run out of strength
- **THEN** `out_of_breath` is heard again

#### Scenario: Solo, a shark and then the last strength
- **GIVEN** one offline player in the water who has just been bitten, with two warnings waiting their turn
- **WHEN** they get down to eight seconds of strength
- **THEN** `out_of_breath` is the next warning heard
- **AND** if they climb out before its turn, it is not heard at all

#### Scenario: Solo, ashore and worn out
- **GIVEN** one offline player with little strength left in the water
- **WHEN** the crossing ends and the screen goes dark
- **THEN** `tired_low` is not heard until the screen is clear, and then once

#### Scenario: Solo, with a vest
- **GIVEN** one offline player who wears a life vest
- **WHEN** they swim with no strength left
- **THEN** neither sound is heard

#### Scenario: A guest in the water
- **GIVEN** a host on the deck and a guest in the water
- **WHEN** the guest has under eight seconds left
- **THEN** the guest hears `out_of_breath` once, and the host does not

#### Scenario: Back in the water
- **GIVEN** a guest whose line dropped while they were in the water
- **WHEN** they come back to the run with seven seconds of strength left
- **THEN** they hear `out_of_breath` once, two seconds after

### Requirement: A friend's drink is a swallow
- When one player drinks what another holds out to them, each peer near SHALL hear `sip_id` from the one who drinks, once, as the cup reaches their hands, and `mate_db` softer if its own player is neither of the two. It SHALL NOT be heard as a thing handed over, nor with the drinker's own meters' cue.
- When the two are further apart than a hand reaches, `thrown_id` SHALL be heard first, from whoever threw it.
- What is taken into the bag and not drunk SHALL be heard as handed over, as ever.

#### Scenario: Solo, one's own cup
- **GIVEN** one offline player with a cup of water
- **WHEN** they drink it
- **THEN** `drink_gulp` is heard once, and no `hand_over`

#### Scenario: Three round one cup
- **GIVEN** three players together, one of them thirsty and with a full bag
- **WHEN** another holds out a cup to them
- **THEN** each hears `drink_gulp` once, and the third hears it softer, and no second one for a friend who drinks beside them

#### Scenario: From four tiles off
- **GIVEN** a host with a full bag, and a guest with a cup four tiles away
- **WHEN** the guest throws it to them
- **THEN** both hear `throw_out` and then `drink_gulp`

### Requirement: A house that does not answer is told
As the invite window writes that nobody answers, because the house it called last has not for as long as it rings (`HostCalls.OFTEN_FOR_S`), it SHALL say so with `no_answer`, once for that call, whether it is in sight or not. A house called before that one, and one of which the window says something else (it has this house's own address), SHALL make no sound. The call as it starts and a friend who comes in SHALL make no sound of the window's own.

#### Scenario: Nobody home
- **GIVEN** a host who pasted a friend's message and went to look at something else
- **WHEN** three minutes go by with no answer
- **THEN** `no_answer` is heard once, and not again while the house is still called

#### Scenario: Two friends called
- **GIVEN** a host who pasted one friend's message and, a minute later, another's
- **WHEN** neither of them answers
- **THEN** `no_answer` is heard once, as the window says it of the second

#### Scenario: Solo, nobody to call
- **GIVEN** one offline player
- **WHEN** they play a run
- **THEN** there is no such window and no such sound

### Requirement: The sea and the night have tunes in turn
The sea SHALL have two tunes by day (`sea_day`, `sea_day_punto`) and two by night (`sea_night`, `sea_night_nengon`), and the night on an island three (`music_night`, `music_night_criolla`, `music_night_trova`). These lists, and those of a squall, SHALL go round: each run SHALL open each of them with the tune after the one that the run before opened it with, by the number of the run ("The first beach has two mornings"), and within a run each list SHALL go on from the last tune that was heard of it, from one crossing to the next and from one night to the next. So within a run no list with more than one tune SHALL give the same one twice running, but for one that was hardly begun. A tune that was stopped before `heard_after_s`, by another music or by the place, SHALL count as not heard and SHALL be the next one still. A tune that plays to its end SHALL count as heard, and so SHALL one whose file is missing. A run that was left for later and goes on SHALL open its lists by the number it has then ("The first beach has two mornings"), and so as it did at first when no other run was counted meanwhile. No list SHALL name a tune twice, and the tuning's `problems()` SHALL say so of one that does. A new tune SHALL be a word in the data (`vitrola_tuning.tres`). Each peer SHALL go by its own profile and its own ears, and this SHALL be the same with exactly one player, offline: no synced property, no RPC and none of the game's random numbers.

#### Scenario: Solo, the crossings of a run
- **GIVEN** one offline player in the first run of their install
- **WHEN** they make three crossings by night and three by day, long enough to hear the tune of each
- **THEN** the nights open with `sea_night`, `sea_night_nengon` and `sea_night`, and the days with `sea_day`, `sea_day_punto` and `sea_day`

#### Scenario: Solo, the next run
- **GIVEN** the same player in the run after it
- **WHEN** they cross
- **THEN** the first night opens with `sea_night_nengon` and the first day with `sea_day_punto`

#### Scenario: Solo, three songs for the night
- **GIVEN** one offline player on an island through a long calm night
- **WHEN** four songs have played
- **THEN** all three were heard, in the order of the list from the one the run begins with, and none twice running

#### Scenario: Solo, a run left for later
- **GIVEN** one offline player who left their first run for later
- **WHEN** they go on with it and cross by night and by day
- **THEN** they hear `sea_night` and `sea_day`, as when it began; and if a run with friends was counted meanwhile, `sea_night_nengon` and `sea_day_punto`

#### Scenario: Solo, a tune with no file
- **GIVEN** one offline player whose list for the day at sea begins with a tune that has no file
- **WHEN** they sail by day
- **THEN** after one rest the second tune of the list plays

#### Scenario: Solo, a crossing too short to hear it
- **GIVEN** one offline player whose tune was cut by the landing before `heard_after_s`
- **WHEN** they cross again at the same time of day
- **THEN** the same tune opens it

### Requirement: The sea keeps its tune
On a crossing, by day, by night or in a squall, the calm music SHALL NOT stop for a music above it. The tune SHALL stay asked for, so that the audio service lays it down where it was and takes it up from there as soon as the turn is its own again, with no breath in between. Only the seconds in which it is heard SHALL count towards its length. A rest that a music above it falls into SHALL wait too, and go on with the seconds it had. A tune with fewer seconds left than the tuning's `sea_least_s` SHALL NOT be brought back: it is over, and its rest begins. When the place changes, by a landing, by the hour or by a squall, a tune that waits SHALL be asked down to 0 at once, as one that plays is. On an island nothing changes ("Whose turn it is"). This SHALL work the same with exactly one player, offline, and SHALL write nothing to the session.

#### Scenario: Solo, a shark at second thirty
- **GIVEN** one offline player whose tune of the sea has played for half a minute, and a shark whose pass lasts six or seven seconds
- **WHEN** its fin is no threat any more
- **THEN** within four seconds the same tune is heard from where it was, and it plays to its end

#### Scenario: Solo, the landing
- **GIVEN** one offline player at sea whose tune waits under the danger's
- **WHEN** they land
- **THEN** the tune is asked down to 0, and what follows is the island's

#### Scenario: Solo, night falls over a danger
- **GIVEN** the same player, whose day tune waits
- **WHEN** the night begins
- **THEN** the day's tune is asked down to 0, and after the danger and the short rest one of the night's is asked for

#### Scenario: Solo, a shark in the squall
- **GIVEN** one offline player whose crossing's squall has its tune
- **WHEN** a danger or the cutter's march takes the turn and goes
- **THEN** the same tune goes on from where it was

#### Scenario: Solo, the last bar
- **GIVEN** one offline player whose tune has fewer than `sea_least_s` seconds left
- **WHEN** a danger takes the turn
- **THEN** the tune is over and its rest begins

### Requirement: What was after them stays behind
As this peer's player begins to ride a crossing, and as they stop riding it, the danger state SHALL be calm at once, with no hold and no wait, and the patrol layer SHALL be at 0: what was after them on the island cannot follow, and neither can what was after them at sea. A threat of the new place SHALL start the danger as it always does, with no minimum of calm before it. The tune that has the turn among the danger's, and among the marches, SHALL stay as it was. Each peer SHALL go by the crossing that the player it hears with rides, and this SHALL work the same with exactly one player, offline.

#### Scenario: Solo, chased to the raft
- **GIVEN** one offline player with a soldier running after them and the danger's tune playing
- **WHEN** they push off
- **THEN** the danger's tune is asked down to 0 at once, and the sea's tune is asked for after the short rest

#### Scenario: Solo, a shark at the landing
- **GIVEN** one offline player at sea with a shark's danger on
- **WHEN** they land
- **THEN** the danger's tune is asked down to 0 at once

#### Scenario: Solo, somebody waits for them ashore
- **GIVEN** the same player, and a soldier who runs after them as they land
- **WHEN** the danger's enter delay has passed
- **THEN** the danger's tune is asked for, and it is the one that had the turn

### Requirement: A crab has the music of the beach
A dead player who walks as a crab is ashore, beside somebody who stayed, whomever they had watched before. For them the run's tunes, the danger, the patrol's march, the beds of the sea and the weather, the place beds (the surf, the growth, the lagoon and each ground's own), the island's fires, nightfall, hurricane and lightning, the camp's radio, a Músico's song and the motors SHALL be those of the island, and what is near SHALL be measured from where the crab is. They SHALL hear neither the march, the motor, the loudhailer, the siren nor `lost_them` of a cutter on a friend's crossing, nor how that crossing ends, nor a song played aboard it. A dead player who watches a friend at sea and is no crab SHALL go on hearing with that friend. Alone there is nobody to be a crab beside, and nothing changes with exactly one player, offline. It SHALL be read from what the peer already draws: no synced property and no RPC.

#### Scenario: A cutter far out
- **GIVEN** three players, of whom one is dead and had watched the second, who has sailed, and walks as a crab beside the third
- **WHEN** a cutter comes for the second, chases them and loses them, and they land
- **THEN** the crab's player hears none of it, and has the island's tune

#### Scenario: A boat of that beach
- **GIVEN** the same crab
- **WHEN** a patrol boat of the island comes near it, and then a soldier runs after somebody beside it
- **THEN** it has the boat's march, and then the danger's tune

#### Scenario: The sound of that beach
- **GIVEN** the same crab beside the sea, a fire and a bench at work, by day
- **WHEN** this peer reads what its player hears
- **THEN** the surf, the fire's crackle and the radio are asked for at the crab's distance from each, and as night falls its sound is played; and before the player walked as a crab none of them was

### Requirement: The cutter has the march and leaves a sigh
While this peer's player rides a crossing with a coast guard cutter, the raw level of the patrol layer SHALL be the cutter's: from 0 to 1 over the `lead_s` of its call, 1 while its light looks for them, while it chases them and as it rams them, and 0 before its call, in port and from the moment it has passed or lost them. The level SHALL move in the same steps as a boat's, with whichever of the marches has the turn, and a shark's danger SHALL silence it as any danger does. It SHALL be the same for the American cutter. As the cutter loses them, `lost_them` SHALL be heard once by every peer that rides the crossing. A pass that saw nobody SHALL say nothing, nor SHALL a ram, and a peer that first sees the crossing when it is already lost, or still settles, SHALL hear nothing. This SHALL work the same with exactly one player, offline. It SHALL be read from the pass as the peer holds it: no synced property, no RPC, nothing written to the crossing and none of the game's random numbers.

#### Scenario: Solo, chased and lost in the dark
- **GIVEN** one offline player on a raft whose crossing has a cutter
- **WHEN** it is called, finds them, chases them and loses them in the dark
- **THEN** the march grows through its call in equal steps, is whole through the light and the chase, and is asked down to 0 as it loses them, with one `lost_them`; and the sea's tune goes on where the march cut it

#### Scenario: Solo, tied down
- **GIVEN** one offline player who lies tied while the cutter goes by
- **WHEN** it has passed without seeing them
- **THEN** the march was whole while its light went over them and is asked down to 0, and `lost_them` is not heard

#### Scenario: Solo, rammed
- **GIVEN** one offline player whom the cutter catches
- **WHEN** the ram ends the crossing
- **THEN** the march was whole until then and `lost_them` is not heard

#### Scenario: Somebody who comes in late
- **GIVEN** a peer that first sees the crossing after the cutter has lost them
- **WHEN** the crossing goes on
- **THEN** it hears neither the march nor `lost_them`

#### Scenario: Host and guest
- **GIVEN** a host and a guest on one raft
- **WHEN** the cutter comes, chases them and loses them
- **THEN** each has the march and one `lost_them`, and a third player ashore has neither

### Requirement: The lobby has a tune of its own
While the shell is in a group's lobby its loop SHALL be `music_lobby_domino`: for the host and for each guest, while the lobby still opens, and in the lobby of a rematch. The bank SHALL name it (`lobby_music`), beside the title's; with none named the lobby keeps the title's. The screen where a guest joins SHALL keep the title's until the lobby shows. As the lobby shows, the title's loop SHALL go down while the lobby's comes up, by the fades of the bank, which SHALL be as long as each other, so that the two are never both whole and there is no silence between them. A run that begins SHALL ask it down to 0, and whoever goes back to the title, or is sent out because the host is gone, SHALL have the title's again. It SHALL be softer than the title's, for people talk over it. It SHALL be read before it is asked for ("The first screen does not wait for the sounds"), but on a phone, where it is read as the lobby shows ("A phone holds only the music it plays"). A run begun alone has no lobby and SHALL never ask for it. Nothing is sent for it.

#### Scenario: A host and a guest
- **GIVEN** a host who has opened a lobby
- **WHEN** a guest joins it
- **THEN** each of them has asked for the lobby's loop as their own lobby showed, the guest kept the title's until then, and the title's is asked down to 0

#### Scenario: The run begins, and another
- **GIVEN** the same two in the lobby
- **WHEN** the run begins, ends, and the host calls for another
- **THEN** the lobby's loop is at 0 through the run and the summary, and is asked for again in the new lobby

#### Scenario: Whoever leaves
- **GIVEN** a guest in the lobby
- **WHEN** they leave it, or the host goes
- **THEN** the lobby's loop is asked down to 0 and the title's is asked for

#### Scenario: Solo, no lobby
- **GIVEN** exactly one player, offline
- **WHEN** they begin a run from the title, end it and come back
- **THEN** the lobby's loop was never asked for

### Requirement: A phone holds only the music it plays
- On a phone, a score (a loop on Música) SHALL be read as it is asked for, SHALL be heard in that same frame, and SHALL leave the memory 30 seconds after the last player of it is gone (while a solo run is paused they do not run): not while it goes out and not while a higher turn has the word. Asked for again within those seconds it SHALL not be read again.
- The title's tune SHALL still be the first file read, and SHALL leave the memory as the others do once a run has begun.
- The scores that come with no warning (a danger, the patrol, the boss: a turn of 5 or more) and every sound that is no score SHALL be in memory from the title on, and stay.
- What a phone is SHALL be asked of the machine, and not of what is in the player's hands.
- On a computer nothing SHALL leave the memory.
- It SHALL be the same with exactly one offline player, and nothing in the simulation changes.

#### Scenario: Solo, ashore from the title on a phone
- **GIVEN** a phone on the title, whose tune plays
- **WHEN** the player goes ashore alone
- **THEN** the title's tune goes out and leaves the memory, and going back to the title plays it again

#### Scenario: Solo, a tune ends on a phone
- **GIVEN** a score that plays on a phone
- **WHEN** it has gone out and nobody asks for it for half a minute
- **THEN** it leaves the memory, and asked for again it is heard in the same frame

#### Scenario: Solo, a danger takes the word on a phone
- **GIVEN** a score that plays on a phone
- **WHEN** a danger's music takes its turn
- **THEN** the danger's was in memory before, and the score stays there for as long as it waits

#### Scenario: Solo, a radio that comes and goes on a phone
- **GIVEN** a score that has gone out on a phone
- **WHEN** it is asked for again a few seconds later, over and over
- **THEN** its file is read once

#### Scenario: Solo, on a computer
- **GIVEN** a score that has ended on a computer
- **WHEN** nobody plays it any more
- **THEN** it is still in memory

### Requirement: Two knocks say a build is done
A finished build SHALL be heard as two knocks from where it stands, by each peer that sees its dust. The raft that has just come to half its work lands in dust too, and SHALL NOT knock: there is as much left to do.

#### Scenario: Solo, half a raft
- **GIVEN** one offline player who works the raft with everything in it
- **WHEN** its work passes the half, and then the whole
- **THEN** it lands in dust both times, and the two knocks are heard the second time alone
