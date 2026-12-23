# audio Specification

## Purpose

TBD - created by archiving change danger-music. Update Purpose after archive.

## Requirements

### Requirement: A real threat starts the danger stem
Each peer SHALL work out, from state the host already syncs, whether a real threat is engaged on its own player, and SHALL ask the audio service for the danger stem at its level while its danger state is on and at 0 while it is off. A threat is: a creature in a state the tuning lists as near, within the tuning's reach of the player; a creature in a state the tuning lists as island-wide, anywhere, while the player is not riding a crossing; or, on the crossing the player rides, a warned shark fin that was not shooed, until the tuning's linger after its strike time. A warning (a raid gathered at its nest, a patrol boat on its lap or on the horizon, a dinghy rowing in) SHALL NOT be a threat. A player who is dead or has no body hears no danger. This SHALL work the same with exactly one player, offline.

#### Scenario: A patrol alert, solo
- **GIVEN** one offline player on an island whose patrol boat goes on alert
- **WHEN** the alert has lasted the enter delay
- **THEN** the danger stem is asked for at its level

#### Scenario: A chase out of reach
- **GIVEN** a crab chasing someone more than the engage reach from this peer's player
- **WHEN** the peer reads its state
- **THEN** it is not a threat to this peer

#### Scenario: A fin beside the raft
- **GIVEN** a rider on a crossing whose shark pass was warned
- **WHEN** the fin was not shooed and its strike is not more than the linger behind
- **THEN** it is a threat; a shooed fin is not

### Requirement: The danger state holds
The danger state SHALL start only after a threat has lasted the tuning's enter delay, SHALL last at least the tuning's minimum, and SHALL end only after no threat has been read for the tuning's quiet wait; a threat that returns during the wait starts the wait again. After it ends, a new danger SHALL NOT start before the tuning's minimum calm. A near threat that started a danger SHALL keep it out to the tuning's wider reach.

#### Scenario: The threat ends
- **GIVEN** a danger that has played longer than its minimum
- **WHEN** no threat is read for less than the quiet wait
- **THEN** the stem is still asked for; once the wait has passed it is asked down to 0

#### Scenario: Stepping across the edge
- **GIVEN** a danger started by a creature inside the engage reach
- **WHEN** the creature is beyond the engage reach but inside the wider reach
- **THEN** it is still a threat

### Requirement: The patrol layer follows the boat in steps
Each peer SHALL ask for the patrol stem at a level set by the nearest patrol boat: growing over its horizon warning to the tuning's horizon level, by distance while it is in sight (full within the near distance, 0 at the far distance), and the tuning's squad level while its squad's dinghy is out. The level SHALL move in the tuning's number of equal steps and SHALL change step only when the raw level is more than the tuning's slack past the edge of the current step. While the danger state is on the level SHALL be multiplied by the tuning's factor, which is 0: the danger's music and the patrol's are whole pieces and never sound together. A player riding a crossing, dead or without a body SHALL hear no patrol layer.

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
The danger state and the patrol layer SHALL read synced state only and SHALL write nothing to the session, its bodies, creatures or crossings, add no synced property or RPC and draw no random number.

#### Scenario: Thirty seconds of danger
- **GIVEN** a solo run with a crab chasing and a boat on alert, both held still
- **WHEN** the music runs for 30 s
- **THEN** the boat's, the crab's and the player's state are unchanged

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
A player who rides a crossing, is dead or has no body SHALL hear none of the three place beds. The place beds SHALL read only the terrain and the player's tile, SHALL write nothing to the session or its players, and SHALL add no synced property and no RPC.

#### Scenario: A dead player
- **GIVEN** a player near the sea who dies
- **WHEN** the peer reads its state
- **THEN** the three loops are asked down to 0

#### Scenario: Same run with and without them
- **GIVEN** the same solo run stepped twice with the same intents, once with the place beds and once without
- **WHEN** every frame's simulation state is compared
- **THEN** it is equal on every frame

### Requirement: A work radio by day
Each peer SHALL ask the audio service for the work radio's loop while, on that peer: the day phase is one the tuning lists (never the night); a tick of work landed within the tuning's camp reach of a camp thing (a fire, a bench, a build site or a raft) no longer ago than the tuning's linger; and its own player is alive, on the island and within the tuning's far distance of that camp thing. The level SHALL be full within the tuning's near distance and fall to 0 at its far distance. Otherwise the loop SHALL be asked down to 0. The loop SHALL be one made by the repository's own sound tool: no existing song, no station name and no voice. One player's work SHALL count, so this works with exactly one player, offline.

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
Every sound the game plays SHALL be listed by id in one sound bank content file, with its audio file, bus (Efectos, Ambiente or Música), level, loop flag, random pitch spread and shortest repeat interval. The cue thresholds (motor swell, low thirst, thunder interval) SHALL live in the same file. Every id SHALL resolve to a tracked audio file, and every loop's file SHALL loop. Adding, replacing or retuning a sound SHALL edit only content data and the credits, never a script.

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
The audio service SHALL play a one-shot sound by its id at its bank level, with its pitch shifted at random within its spread, and SHALL play repeated requests for one id inside its repeat interval once. An empty or unlisted id SHALL play nothing and SHALL NOT fail. The service SHALL report every sound it plays, so checks can read what was asked for without an audio device.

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
The audio service SHALL set a loop to a level by its id. The loop starts when its level rises above silence, fades between levels over its bank fade time, and stops when set to silence.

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
`pickup` SHALL play when the player's bag gains an item, whether picked up or crafted. Taking items out, spending a use, and the first state a peer sees of a bag SHALL play nothing.

#### Scenario: Solo pick-up
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player picks up a piece of driftwood
- **THEN** `pickup` plays once

#### Scenario: Joining with a full bag is silent
- **GIVEN** a client rejoining a run with 4 items in their bag
- **WHEN** the host's state arrives
- **THEN** `pickup` does not play

### Requirement: Low-thirst cue
`thirst_low` SHALL play when the player's thirst falls to 25 or less, the step at which the Sed bar starts to pulse. It SHALL play again only after thirst has risen above 30 and fallen to 25 again. A player first seen at 25 or less is not warned until thirst has been above 30.

#### Scenario: Solo low thirst warns once
- **GIVEN** a solo player, offline, whose thirst is 26
- **WHEN** thirst falls to 25, then to 10
- **THEN** `thirst_low` plays once
- **AND** after a coconut raises thirst to 40, a later fall to 25 plays it again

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
- The `wind` loop SHALL play while the player rides a crossing and while a squall blows, louder in a squall.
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
- `arrival` SHALL play when the player's crossing ends with the player alive, and lower and softer when the current carried the vessel past its island.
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
- **GIVEN** a solo player, offline, riding a crossing
- **WHEN** the crossing ends with the player alive
- **THEN** `arrival` plays once

#### Scenario: Carried past
- **GIVEN** a solo player, offline, whose raft drifted past its overshoot line
- **WHEN** they land
- **THEN** `arrival` plays once, lower

### Requirement: The patrol motor swells over the horizon warning
While a patrol boat is in its horizon warning (the seconds before its lap, 20 s in the coast patrol's data), every peer SHALL play the `patrol_motor` loop. It swells from the bank's low level at the warning's start to its high level at the warning's end. This is the sound half of the Fable review's H5 warning; the horizon band's mark is unchanged. With exactly 1 player (solo, offline) the warning sounds the same.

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
While a patrol boat is in sight (on its lap, alerting, searching or chasing), the `patrol_motor` loop's level SHALL follow the boat's distance from the player's view: loudest within the bank's near distance, fading to its far level at the far distance. A boat that is away or docked SHALL be silent. With several boats, the loudest sets the level.

#### Scenario: The boat leaves
- **GIVEN** a solo run with a patrol boat whose lap ends
- **WHEN** the boat goes away
- **THEN** the `patrol_motor` loop fades to silence

### Requirement: Loudhailer
Each time a patrol boat calls out (each new loudhailer line shown over it), every peer SHALL play one sound once: `patrol_alert` while the boat is on alert, and `patrol_calm` for any other call. The first state a peer sees of a boat plays nothing. The cutter of a crossing keeps `loudhailer`.

#### Scenario: Solo alert
- **GIVEN** a solo player, offline, spotted by a patrol boat's searchlight
- **WHEN** the boat calls out its alert
- **THEN** `patrol_alert` plays once

### Requirement: Audio never changes the simulation
Sound SHALL be client-side output only. Choosing, playing, muting or failing to play a sound SHALL NOT change any simulated state: positions, meters, inventories, creature brains, the weather or the game's random rolls. Sound SHALL add no synced property and no remote call. A solo run with sound SHALL reach the same state as the same run without it.

#### Scenario: Same run with and without sound
- **GIVEN** two identical solo runs, offline, with exactly 1 player, one with the run's sound cues attached and one without
- **WHEN** both run the same 600 frames of input, through a pick-up, a crab pinch and a patrol warning
- **THEN** both end in the same simulated state

### Requirement: Loops end with the run
Every loop SHALL stop when its run ends, however it ends: death, the run summary, abandoning the run, or the host being lost. In this pass no sound SHALL play on the title, lobby, credits or summary screens.

#### Scenario: Solo death silences the sea
- **GIVEN** a solo run, offline, at night with the `sea` and `night` loops playing
- **WHEN** the player dies and the run summary shows
- **THEN** no loop is playing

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
- **THEN** it writes the same twelve generated files, byte for byte on the machine that wrote them and within one step of the last bit on another
- **AND** it leaves the three recordings untouched

#### Scenario: Every file is credited
- **WHEN** the verification checks run
- **THEN** every audio file under the game's audio folders appears in its folder's licence file and in the asset credits

### Requirement: Approved recordings
A sound from outside the repository SHALL be added only after the owner has approved that file. Its author, licence and source page SHALL be recorded in its folder's licence file and in the asset credits, no own-work entry SHALL claim it, and the generator SHALL never write it. In this pass `sea`, `wind` and `thunder` are approved CC0 recordings (owner Q2 B), and the other twelve sounds are generated.

#### Scenario: A recording is credited to its author
- **GIVEN** `thunder` is an approved CC0 recording
- **WHEN** the verification checks run
- **THEN** its folder's licence file names its author, its CC0 licence and its source page
- **AND** no own-work entry claims it

### Requirement: Creature voices are data
A creature's sounds SHALL be fields of its `CreatureData` ("Sounds" group): a hurt sound played as its synced hit count grows, a windup sound played as its synced windup starts, a death sound played where it died, and a map from its brain's state names to the sound played as it turns to that state. Every id SHALL be a one-shot of the standard sound bank and every state name one of its brain's. A struck creature whose data names no hurt sound plays the tuning's default hit.

#### Scenario: The moray rises
- **GIVEN** a solo run with a moray 4 tiles east of the player, already seen once
- **WHEN** its synced state turns to `RISE`
- **THEN** `moray_rise` is played once, from the right, at its bank level

#### Scenario: A crab winds up and is struck
- **GIVEN** a land crab beside the player, already seen once
- **WHEN** its windup starts and grows, and later its hit count grows by one
- **THEN** `crab_click` is played once and `hit_shell` once

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing is heard, and every death puff of an animal; the puff of a thing that came apart plays `take_apart`, or `washed_off` while the hurricane blows, and never the animals' sound; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting plays once as its bar shows and its roar as it turns enraged. A sighting's carrier plays its route's call as it shows, and a tended carrier plays the net cut and each feeding. A raft stove plays as it is lit.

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
Each peer SHALL play a day birds bed while its player is on an island and the weather is not a squall: at the bank's day level by day, at its edge level at dawn and dusk, and not at night. It SHALL play a rain bed at the bank's rain level in every squall, on an island and at sea.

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
While this peer's player rides a crossing with a coast guard cutter, the patrol motor loop SHALL be at the louder of the island's boats and the cutter. The cutter SHALL be silent before its call and in port. Through its call it SHALL rise steadily in dB from the bank's `motor_low_db` to `motor_high_db`, stay there through the sweep, the chase and the ram, and after a pass or a loss fade linearly to silence over the bank's `cutter_fade_s`.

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
On an island, while the current weather is one of the sound bank's `breeze_weathers` (the trade wind), the wind loop SHALL play at the bank's `wind_breeze` level. Riding a crossing keeps the crossing's wind level and a squall keeps its own, whichever is louder; in calm on an island the wind stays silent. The level is sound only and never changes the simulation. It sounds the same with exactly 1 player, offline.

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
The title's loop SHALL play under every menu and be silent in a run and under the summary. The summary SHALL start its ending's theme. A run's end SHALL stop the run's loops and keep the title's and the endings' loops.

#### Scenario: The summary's theme survives the run's end
- **GIVEN** the summary started its ending's theme
- **WHEN** the run's sounds stop
- **THEN** the theme still plays and the run's beds and songs are gone

### Requirement: A loop holds nothing cached at quit
A loop SHALL play a copy of its bank stream that has no resource path, made once per loop id and reused, so a loop still stopping as the game quits leaves no cached resource in use.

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
Beside the surf, the inland bed and the lagoon, a kind of ground MAY have a bed of its own, as rows of the ambience's data (`MonteTuning.beds`: the loop, the grounds, the near and far distances, the day and night levels). Each peer SHALL hear it by the distance from its own player to the nearest cell of those grounds, and not on a crossing, dead or gone. A row that is the sea on that ground SHALL also fall with the distance to the sea and be heard from the sea's side. A row MAY name the islands it is heard on (`only_on`: the id of a layout, a chain or a chain's variant), and with no ground it is the air of the whole island. The reef flats crackle; the wreck's deck and the buoy's have the iron; the river mouth has its river; the secret cay has a tone of its own. The mangrove has one by day and its frogs at night (the hammock too); the cliff has the waves breaking on it. It SHALL work the same with one offline player.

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
A set piece, a standing POI and the dominoes table MAY name a voice in their data (`PlaceVoice`): a sound of the bank, the phases it is heard in and its level. A loop SHALL be heard all the while, louder the nearer and from its side, within the placed cues' hearing; a one-shot SHALL come back after a gap drawn between the voice's least and most by each peer's own dice, never the simulation's. A set piece speaks while it is open, or for good when its voice says so; the table, while a game is on. The queue at the well murmurs, the wedding plays, the buoy rings its bell, the dominoes clack. Nothing of the game hears them: they are no noise on the host's bus. One offline player hears them the same. A voice whose sound the bank does not have, or whose gap does not rise from above 0, SHALL be a content error.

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
For the body whose meters the HUD shows, Ánimo falling at once by the hit margin, or falling into a lower Ánimo tier, SHALL play `morale_down` once; Ánimo jumping up SHALL play `morale_up`, unless another meter jumped in the same frame, which plays `use_done` alone. The first tier seen of a body SHALL only set where it starts.

#### Scenario: Solo, a slow fall into the low tier
- **GIVEN** one offline player at 50.5 Ánimo
- **WHEN** it drifts down to 49 in small steps
- **THEN** `morale_down` plays once, as the tier changes

#### Scenario: Solo, a joke lifts them
- **WHEN** Ánimo rises by 10 at once and nothing else moves
- **THEN** `morale_up` plays, and `use_done` does not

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
Each peer SHALL play, from the state it already holds: the swell's call once as it is called, panned toward its side, and its crash once as it lands, with a splash if this peer's player was swept; a boatman's motor once as it catches; a bell for each flower and for the cross laid at a rite point; a crackle as the scrub starts to smoulder and a louder one as it flares; a creature's voice as its voice count grows; and, on the peer that asked, a coin clink for a trade taken or given and the refuse sound for any other answer. What a person says over their head is heard as "People talk with an instrument" says. The first state seen of anything only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: A swell from the east
- **GIVEN** one player riding a raft with a swell from the east at 20 s
- **WHEN** the crossing runs past 20 s
- **THEN** `swell_call` is played once from the right, then `swell_crash` once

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
Each peer SHALL play, from the island's tide it already holds: `tide_flood` once as the tide comes in and `tide_ebb` once as it goes out, placed at the tidal ground (band, cave chamber, mangrove rim, tide pools) nearest its player and not at all beyond hearing; `big_splash` once if its player stands in the cave's chamber as the tide comes in; `tide_surge` once as the king tide comes in, placed at its nearest flooded cell, and `tide_ebb` as it goes out; `tide_surge` once for each step of the last tide on the final bar, unplaced, the last step `tide_last_db` louder; and `tide_surge` once for each rise of the hurricane's surge, unplaced, and `tide_ebb` once when it falls to nothing. A tide first seen (a new island) only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: The tide turns
- **GIVEN** one player offline standing near the sandbar's band at low tide
- **WHEN** the clock passes the next turn, then the one after
- **THEN** `tide_flood` is played once from the band, then `tide_ebb` once

#### Scenario: Caught in the chamber
- **GIVEN** a solo player standing in the cave's chamber at low tide
- **WHEN** the tide comes in
- **THEN** `tide_flood` and `big_splash` are played

#### Scenario: The last tide
- **GIVEN** a solo player on the final bar
- **WHEN** the last tide takes its first step, then its last
- **THEN** `tide_surge` is played once at its bank level, then once `tide_last_db` louder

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
Each peer SHALL play, from state it already holds: `whale_blow` as the sperm whale turns to BREATHE; `remora_suck` as the remora turns to CLING; `snake_hiss` as the boa turns to RISE and as the iguana's windup starts; `dog_growl` as a feral dog turns to GROWL and `dog_bark` as it turns to DART; `mosquito_whine` as the mosquitoes or the jejenes turn to BITE; all placed as creature cues are. A patrol SHALL be heard on the loop its `PatrolData.motor_sound_id` names (the jet-ski on `jetski_motor`, the boats and the cutter on `patrol_motor`), at the loudest level of the patrols on that loop, and silent once none is near. `gofast_motor` SHALL play, placed at the smugglers' figure, when they come ashore, when they put out, and when they leave for good while ashore. On the crossing its player rides, `line_bite` SHALL play once as a fish takes the stern line, `line_snap` once as the line parts and `hit_fish` once as a fish is landed. A first look only seeds. Every one-shot id SHALL be a one-shot of the standard sound bank and `jetski_motor` a loop on the effects bus.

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
Each peer SHALL play the run's calm music one tune at a time: a tune once through, then a rest of the tuning's length, then another. When the place has more than one tune the next SHALL NOT be the one just heard. The first rest of a place SHALL be the tuning's short one. A peer whose own player is dead, gone from the island or without a body SHALL ask for none. The tunes, the rests and which tune belongs where SHALL be data (`vitrola_tuning.tres`), so a new kind of island gets its tune by a row. This SHALL work the same with exactly one player, offline, and SHALL read only state the peer already holds: no synced property, no RPC, nothing written to the session and dice of its own.

#### Scenario: A day ashore, solo
- **GIVEN** one offline player on a reef by day with nothing near
- **WHEN** a long day is stepped through
- **THEN** each tune is asked for once through, a rest between the tuning's least and most follows it, no tune comes twice running, and every tune of the reef is heard

#### Scenario: A dead player
- **GIVEN** a tune playing
- **WHEN** this peer's player dies
- **THEN** it is asked down to 0 and none follows

### Requirement: The place chooses the tune
The tunes SHALL come from where this peer's player is: by day on an island, the tunes of its chain family, its own first, and those that suit any island; at night on an island the night's songs; on a crossing the sea's by day, by night or in a squall; and on an island in a squall the storm's. Every chain family SHALL have a tune of its own that no other has. When the place changes the tune playing SHALL be asked down to 0 at once and the new place's first tune SHALL follow after the short rest.

#### Scenario: Night falls
- **GIVEN** one offline player on an island by day, its tune playing
- **WHEN** the night begins
- **THEN** the tune is asked down to 0, and within the short rest one of the night's songs is asked for

#### Scenario: Pushing off
- **GIVEN** one offline player who boards a vessel
- **WHEN** the crossing is under way
- **THEN** the sea's tune is asked for after the short rest

### Requirement: Whose turn it is
Every score that plays in a run SHALL have a turn in the sound bank, and no other sound SHALL have one. While scores of different turns are asked for at once, only those of the highest turn SHALL be heard; the others SHALL fade out and wait paused where they were until the turn is theirs again. The order SHALL be, lowest first: the work radio, the run's calm tunes and the night's songs, music somebody nearby plays (the contest's radio, the wedding), a Músico's song, the patrol's march, the danger's conga, a boss's mambo. A score asked for under the bank's turn level SHALL take nobody's turn. The calm music SHALL stop for the music above it, and SHALL start anew the tuning's breath after that has gone.

#### Scenario: A chase in the middle of a tune
- **GIVEN** one offline player, a tune playing and the radio on at camp
- **WHEN** the danger stem is asked for
- **THEN** only the danger is heard; when it has gone the radio goes on from where it was, and a tune starts after the breath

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
A one-shot in the sound bank MAY list takes besides its file: other files of the same sound, made by the repository's sound generator from the same recipe, as long and as loud as it. Each time such a sound is asked for, one of them SHALL play, never the one just heard. The steps, the strokes, the work on wood, sand and leaf, and the knock on the raft SHALL have at least three. A loop, and a sound that warns of or announces something, SHALL have none. Asking for a sound SHALL NOT change for whoever asks, and the choice SHALL be made on each peer by the audio service's own dice, so it never changes the simulation. This SHALL work the same with exactly one player, offline.

#### Scenario: A walk along the beach, solo
- **GIVEN** one offline player who walks sixty steps on sand
- **WHEN** the steps' files are compared
- **THEN** no two running are the same and every take has been heard

#### Scenario: The thirst warning
- **WHEN** it is asked for five times
- **THEN** the same file plays each time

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
- under way it has the voice its route names, a loop (a motor) or a sound heard again and again after a gap (oars, a dolphin, an old turtle), until it breaks or lands; a route may name none;
- each stroke of a paddle is heard as the paddler's hands are drawn pulling, from the side they paddle on, for every rider;
- it coming apart, floating again and mended with a plank are each heard;
- a player's steps aboard are the deck's, not the sand's.

What a route sounds like SHALL be data on the route, checked with the rest of the content. It SHALL work the same with exactly one player, offline, and SHALL never change the simulation: no synced property, no RPC, no dice of the game's.

#### Scenario: Solo, a boat with a motor
- **GIVEN** one offline player who leaves on La Esperanza II
- **WHEN** the crossing starts
- **THEN** the motor catches and is heard running until she lands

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
Going into the water, climbing back aboard, being tied down and being let loose SHALL be heard for every rider from where they are, a teammate's softer than the player's own. A rider the vessel's own crash or a swell already splashed SHALL not splash again.

#### Scenario: Solo, off the edge
- **GIVEN** one offline player who walks off the raft
- **WHEN** they fall in and climb back
- **THEN** a belly flop is heard, and then somebody dripping on the planks

### Requirement: A fire is heard
On an island, each peer SHALL hear the nearest lit fire as a loop that is full beside it and silent beyond the reach the tuning names, from its side. A fire near it SHALL be heard once as it is lit, as it starts to burn low, as it takes wood, and as it goes out: drowned when a storm blows or it was already low, stamped out otherwise. Something put on its sticks, the roast as it is done and something put in its pot SHALL each be heard once. A fire the island already held when this peer's player came SHALL only crackle.

#### Scenario: Solo, a night's fire
- **GIVEN** one offline player with a fire they built two tiles away
- **WHEN** it burns down to its last minute and they put wood on it
- **THEN** it was heard catching and crackling, then asking for wood, then taking it

### Requirement: The hurricane is heard
- The bank's `squall_weathers` SHALL hold the hurricane, so its wind, rain and thunder are a squall's and the day birds are silent.
- As it is warned, each peer on the island SHALL hear its warning once. Its howl SHALL rise over the last seconds of the warning, be full while it blows and stop as it goes, when the sound of its going plays once.
- While it or a squall blows, gusts SHALL be heard at gaps, levels and sides each peer's audio picks and the game never reads.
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
On the crossing its player rides, each peer SHALL hear a waterspout from its call until it passes, and a rock that the vessel runs into if nobody paddles from the moment it is on the sea: each a loop that grows as it comes, from the side it bears down on. The rock's SHALL stop as soon as the vessel is clear of it and return if it is not. Floating sticks SHALL have no warning sound.

#### Scenario: Solo, a rock ahead
- **GIVEN** one offline player on a raft with a rock on its course four seconds away
- **WHEN** they paddle clear of it
- **THEN** the water breaking on it was heard from its side, and stops as they clear it

#### Scenario: A rock that misses
- **WHEN** a rock comes down a lane the vessel is not in
- **THEN** nothing is heard of it

### Requirement: Fins, mats and the current are heard
Each peer SHALL hear, once each and from where it is: a fin as it comes up (the tiger's with her own sting), its lunge just before the pass lands, or its leaving when a rider shooed it; the lookout's whistle for each thing they call early; a mat of sargassum that catches the vessel; and the current as it starts to push the vessel past its warning.

#### Scenario: Solo, shooed
- **GIVEN** one offline player and a fin beside their raft
- **WHEN** they shoo it before it strikes
- **THEN** it was heard coming up and leaving, and no lunge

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
- Every peer near SHALL hear `guard_grab` as a player is captured and `guard_free` as one gets free, from where they are.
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
No creature SHALL play `compass_rattle`, and none that moves near a player SHALL be mute. A strike that a brain does in one tick SHALL be heard from the state it leaves the creature in. A thief listed in `robbers` SHALL be heard with its own sound in place of `robbed`. A bird colony at rest SHALL be heard by day from where it stands.

#### Scenario: Solo, the shark
- **GIVEN** one offline player with a reef shark circling
- **WHEN** its fin rises and it strikes
- **THEN** `fin_rise` and then `shark_lunge` are heard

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
Every peer near SHALL hear, from its place: a player going under and coming up; a player lying down to rest; a thing handed from one player to another; a heavy find lifted, scraping each stretch it is dragged, and dropped; a branch cut in the mangrove, a flare thrown and a net falling on an animal. What a peer sees for the first time SHALL make no sound.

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
- Of what is asked for in one frame only the sound that says most SHALL play, and none in a frame where the screen played one of `spoken_for`.
- The lobby SHALL sound `seat_in` as a player joins it and `seat_out` as one leaves, and every peer SHALL hear `begin_trip` as its run begins.
- These sounds SHALL play on voices that the solo pause does not freeze.

#### Scenario: Solo, one press
- **GIVEN** the title screen on an install with no network
- **WHEN** the player presses the button that opens the settings
- **THEN** `ui_press` is heard once, and `ui_back` as they go back

#### Scenario: A screen that opens is no move
- **WHEN** a screen opens with its first button lit and nobody pressed a direction
- **THEN** `ui_move` is not heard

### Requirement: Trouble is heard before it is read
- This peer SHALL hear its own player's hunger, health and energy fall to `low_at`, once each until that meter has been over `rearm_above`; the start of a sunstroke; the breath running out in the water; the start of the statuses listed in `alarm_sounds.tres` and the end of those it can cure; and a theft from their bag.
- Two of these warnings SHALL be at least `gap_s` apart, the worst first.
- Every peer SHALL hear a player fall, die and get up: its own at full level, a teammate's from their side and at no loss for distance. While its own player is on their last stand the loop `last_stand` SHALL be held, and stop as they are up or dead.
- Every peer SHALL hear `night_near` once as dusk begins.
- What was so when the run was joined or gone on with SHALL make no sound, a death or an arrest of the last sitting among it.
- The death that ends a run SHALL be heard too, solo and on the host. The tune of a lost run's summary SHALL wait until its bells have rung (`LOST_TUNE_AFTER_S`), never over them.

#### Scenario: Solo, hungry
- **GIVEN** one offline player
- **WHEN** their hunger falls to 24, rises to 30 and falls to 20
- **THEN** `hunger_low` is heard once

#### Scenario: Solo last stand
- **GIVEN** one offline player who goes down
- **WHEN** the last stand begins and they get up in time
- **THEN** `self_down` is heard, the loop beats while it lasts, and `back_up` is heard at its end

### Requirement: What goes right is heard
- This peer SHALL hear, once each as it happens: a skill level and a recipe of its own player, an animal new to its album, a way off learned, what the guards kept, a favour done, a companion who joins and one who dies, a feat of the party, and `boss_won` in place of `feat_done` for the feats listed in `boss_feats`. A page of the libreta SHALL sound only when no other news did in the last 0.8 s.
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
As each prize comes out on a run's summary it SHALL be heard once with its row: `prize`, each a little higher than the last, or `prize_big` for an ending read for the first time and for a new oficio. Prizes that come out together SHALL be heard `prize_gap_s` apart. After the last, `prize_big` SHALL be heard for a higher Experiencia level. A run that won nothing SHALL add no sound.

#### Scenario: Solo, three prizes and a level
- **GIVEN** the summary of a solo run that won a keepsake, two looks and a level
- **WHEN** it is on the screen
- **THEN** `prize` is heard three times and `prize_big` once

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
Each player asleep (a nap, the night, a bed, or waiting for the others to wake) SHALL be heard to `snore`, from where they lie, `snore_after_s` after they lay down at the earliest and then after a gap within `snore_gap_s` drawn by each peer's own dice, in the listener's own time however fast the world runs. The listener's own is lower by `own_snore_db`, and each look has a pitch of its own.

#### Scenario: Solo, a night
- **GIVEN** one offline player who lies down to sleep
- **WHEN** 40 seconds of listening pass, and they get up
- **THEN** `snore` is heard 4 to 8 times, never in the first seconds, and not again once they are up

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
As the HUD's row of miles shows the name of the next act, `act_change` SHALL be heard once.

#### Scenario: Solo, into the next act
- **GIVEN** one offline player who lands on the first island of an act
- **WHEN** the arrival's card leaves and the row shows the act's name
- **THEN** `act_change` is heard once

### Requirement: A loss that goes on is not an alarm clock
While health keeps draining, `hurt_drain` SHALL be heard as it starts and then no oftener than every `drain_sound_gap_s`, in the listener's own time. The glow on the bar follows the drain as before.

#### Scenario: Solo, an open wound
- **GIVEN** one offline player who loses a little health every second
- **WHEN** 20 seconds pass
- **THEN** `hurt_drain` is heard at most twice

### Requirement: Whoever watches hears
- While a peer's own player watches a teammate (dead, or waiting on the shore), every sound that peer places around its player SHALL be placed around the watched teammate's body instead, and the beds, the tunes, the danger music and the sounds of a crossing SHALL be those of the place that teammate is in. As the player changes whom they watch, or comes back, the ears SHALL go along at once.
- A peer whose dead player walks as a crab SHALL hear placed sounds from where the crab is.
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
- While hands are on a rope of the raft, each peer aboard SHALL hear `rope_haul` from that rope, one pull each `haul_every_s`, or each `haul_together_s` with a second pair of hands; softer when the listener's own hands are not on it. Letting go and taking hold again SHALL NOT make the pulls come any sooner.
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
- When the host lets a player throw something to another, each peer SHALL hear the throw (`throw_id`) from the giver, and then `toss_caught` from whoever caught it when it has flown there, or `toss_missed` from whoever was busy, `missed_after_s` after the throw. Whoever was hit SHALL have nothing to say before that. The pick-up sound SHALL NOT be heard for what was caught, nor a tool breaking for one thrown on its last use.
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
- A screen SHALL be able to say one of nine things (`MenuSoundTuning.Said`: refused, no answer, kept, dropped, called, left, done, taken, back) and the one listener SHALL play its sound from `game/resources/menu_sounds.tres`, once, in place of the press that led to it. With no listener nothing SHALL happen.
- Refused SHALL be said for an address that is none, nothing to paste, a key the game keeps, an oficio still locked, a keepsake or a rank that cannot be had or given back, a run that cannot be kept, a router that does not open the port and a host that could not start. A join that fails SHALL be `no_answer`, or `line_dropped` when the host was reached and lost, or refused when what was typed is nobody's name or no address; a port that opens `keepsake_pick`, a key taken `ui_toggle` and one left as it was `ui_back`.
- While a direction is held the highlight SHALL tick no more often than `move_gap_s`, in a list that drops down too. A direction held since before a menu came up, with the player walking, SHALL not tick. Enter in a text field, a letter written with the gamepad and a thing sent to be made SHALL be heard as presses, a look tried on as `ui_toggle`, and the list of things to make as a window that opens and shuts.

#### Scenario: Solo, a key the game keeps
- **GIVEN** one player in "Cambiar teclas" with a row waiting for its key
- **WHEN** they press one the game keeps, and then a good one
- **THEN** `refuse` and then `ui_toggle` are heard, and nothing else

#### Scenario: Nobody at the other end
- **GIVEN** a player who pressed "Conectar" and looked away
- **WHEN** the join fails
- **THEN** `no_answer` is heard once

### Requirement: The run that stops says so
- A guest whose host is lost in a run SHALL hear `line_dropped`, or `run_kept` when the host kept the run for another day, and the title's tune SHALL come up under the window that says so. On the summary a lost host SHALL be `seat_out`.
- "Guardar y salir" SHALL be heard as `run_kept` when the run is kept and as refused when it is not. The saves made while playing SHALL make no sound.

#### Scenario: Solo, tomorrow I go on
- **GIVEN** one offline player ashore
- **WHEN** they leave the run for later
- **THEN** `run_kept` is heard once as the title comes, and no `ui_back`

### Requirement: Papers are heard as they are seen
- A sign or a found page SHALL be `page_turn` as it opens or is turned, and `note_shut` as it is put down.
- Each line written on the landing card after its first SHALL be `pencil_line`, and the scene that gives way to the libreta `page_turn`.
- The storyteller's card SHALL be `card_in`, `card_wait_s` after it comes up, unless a sound that has a caption or is listed in `card_spoken_for` was heard, or a loop that has one came up, since `card_news_s` before it. While another window lies over the card it SHALL wait, and a card that has gone SHALL say nothing.

#### Scenario: Solo, the generator coughs
- **GIVEN** one offline player who starts a generator, which is heard
- **WHEN** the storyteller's card tells of it
- **THEN** `card_in` is not heard

### Requirement: The lobby says who sits down
- A guest SHALL hear `seat_in` once as their lobby first lists who is aboard. The host's call to another trip SHALL be `guamo` in its place.
- When somebody else aboard changes their look and leaves it so for `look_after_s`, one syllable of that seat's instrument SHALL be heard, for each who does.

#### Scenario: Forty shirts
- **GIVEN** a lobby with a friend in it
- **WHEN** they go through three shirts in two seconds and stay with the last
- **THEN** one syllable of theirs is heard, after the last

### Requirement: A volume is heard by what it turns
- In "Sonido", a step of the ambience SHALL play `sample_ambience`, one of the voices a syllable of the player's own instrument, and one of the music `sample_music` while the run is paused, each at the volume just set. The rest SHALL be heard by the button's own press.

#### Scenario: Solo, paused
- **GIVEN** one offline player with the run paused
- **WHEN** they turn the music down a step
- **THEN** `sample_music` is heard at the new volume

### Requirement: The first screen does not wait for the sounds
- Opening the sound bank SHALL read no sound file. The bank SHALL name each file by its path, and a check SHALL fail for an entry that holds one.
- As it starts, the game SHALL begin to read the bank's files on a thread of their own, the title's tune first, then the buttons' sounds, and the endings' music last. The game's own thread SHALL only take over what was read. Nothing else that is made in the background, as the next islands are, SHALL hold the reading up.
- A sound asked for before its file was read SHALL be read then and heard at once. Of a sound with several takes only the one that plays is read. Asking a loop for silence SHALL read nothing.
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
