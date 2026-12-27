## ADDED Requirements

### Requirement: The patrol left behind is not heard at sea
- While the player this peer hears with has left the island by a route, or waits on the next shore, no patrol boat of that island SHALL be heard: neither its motor, whatever loop it has, nor its horizon warning, nor what it calls out, nor the sea that opens or shuts.
- What the boats call meanwhile SHALL be read and dropped, so that nothing of it is heard at the landing.
- Whoever the squad rowed out is aboard one of those boats and SHALL hear it go ("A friend rowed off is no all-clear"), also while they watch a friend who is at sea. Of the rest of what the boats do they SHALL hear what the friend they watch hears ("Whoever watches hears"), and with nobody to watch the motor and the calls, and no landing's steps. Whoever the cutter took at sea is aboard none.
- Each peer SHALL decide for its own ears: a dead player hears what the teammate they watch would, and one who walks as a crab hears the boats of the island, what they call and their landings from where the crab is, though the teammate they watched has left. The beds, the tunes and the crossing stay those of that teammate ("Whoever watches hears"), and if a cutter meets them the motor is the louder of the two. The steps of a landing (`PatrolCues`) SHALL go by the same rule. It writes nothing to the session, adds no synced property or RPC, and is the same solo and offline.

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

## MODIFIED Requirements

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
While a patrol boat is in sight (on its lap, alerting, searching or chasing), the `patrol_motor` loop's level SHALL follow the boat's distance from the player's view: loudest within the bank's near distance, fading to its far level at the far distance. A boat that is away or docked SHALL be silent. With several boats, the loudest sets the level. On a crossing none of them does.

#### Scenario: The boat leaves
- **GIVEN** a solo run with a patrol boat whose lap ends
- **WHEN** the boat goes away
- **THEN** the `patrol_motor` loop fades to silence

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

### Requirement: The cutter's engine follows its pass
While this peer's player rides a crossing with a coast guard cutter, the patrol motor loop SHALL be the cutter's alone, but for whoever walks as a crab: the boats of the island left behind have no part in it. The cutter SHALL be silent before its call and in port. Through its call it SHALL rise steadily in dB from the bank's `motor_low_db` to `motor_high_db`, stay there through the sweep, the chase and the ram, and after a pass or a loss fade linearly to silence over the bank's `cutter_fade_s`.

#### Scenario: The call
- **GIVEN** a solo player on the raft out of the coast cay, the cutter called 2 s of its 8 s ago
- **WHEN** the sound is read
- **THEN** the motor is at the dB a quarter of the way from `motor_low_db` to `motor_high_db`

#### Scenario: The light passes
- **GIVEN** the same player tied down as the sweep ends with nobody seen
- **WHEN** 2 s pass
- **THEN** the motor is at half its high level, and 2 s later silent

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

### Requirement: What was silent is heard
Each peer SHALL play, from state it already holds: `whale_blow` as the sperm whale turns to BREATHE; `remora_suck` as the remora turns to CLING; `snake_hiss` as the boa turns to RISE and as the iguana's windup starts; `dog_growl` as a feral dog turns to GROWL and `dog_bark` as it turns to DART; `mosquito_whine` as the mosquitoes or the jejenes turn to BITE; all placed as creature cues are. A patrol SHALL be heard on the loop its `PatrolData.motor_sound_id` names (the jet-ski on `jetski_motor`, the boats and the cutter on `patrol_motor`), at the loudest level of the patrols on that loop, and silent once none is near. On the crossing its player rides neither loop SHALL have any of the island's patrols in it, but only the cutter ("The patrol left behind is not heard at sea"). `gofast_motor` SHALL play, placed at the smugglers' figure, when they come ashore, when they put out, and when they leave for good while ashore. On the crossing its player rides, `line_bite` SHALL play once as a fish takes the stern line, `line_snap` once as the line parts and `hit_fish` once as a fish is landed. A first look only seeds. Every one-shot id SHALL be a one-shot of the standard sound bank and `jetski_motor` a loop on the effects bus.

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
