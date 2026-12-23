## ADDED Requirements

### Requirement: A landing says one thing at a time
What a landing brings SHALL be heard in turn on each peer: `arrival` as the vessel lands, `act_change` once the shell's fade no longer covers the picture and the name of the act is up, and `skill_up` for a level that the landing gave its player `skill_after_act_s` after that name came up, or as the picture is clear when there is no new act. `skill_after_act_s` SHALL be shorter than the time the name is shown. A level won with nothing over the screen SHALL be heard on the next frame. A level still waiting as its player falls or dies, or as the run ends, SHALL NOT be heard, and the libreta's page of it SHALL stay quiet all the same. The landing that ends the run SHALL have only its own `landing_tune`: whoever's landing it is SHALL hear neither `arrival` nor `skill_up`. This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a new act and a level
- **GIVEN** one offline player whose crossing leads to the first island of an act and gives them a level
- **WHEN** they land
- **THEN** `arrival` is heard under the dark, then `act_change` with the picture, then `skill_up` three seconds later, once each

#### Scenario: Solo, a level and no new act
- **GIVEN** one offline player whose crossing leads to another island of the same act and gives them a level
- **WHEN** they land
- **THEN** `arrival` is heard, and `skill_up` as the picture is clear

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

### Requirement: The march and the conga go on where they were
The bank SHALL be able to say of a loop how many seconds it keeps its place (`keeps_place_s`). Such a loop that has faded out SHALL wait where it was for that long, and when it is asked for again in that time it SHALL go on from there. After that time it SHALL start from its first bar. While it waits it SHALL count as not playing. When the loops are stopped, as they are at the end of a run, nobody's place SHALL be kept. The patrol's march and the danger's conga SHALL keep theirs. The calm tunes and the radio's programmes SHALL NOT, for somebody counts their length from the first bar.

#### Scenario: Solo, away for less than a minute
- **GIVEN** one offline player who has heard the march for ten seconds
- **WHEN** it is gone for forty seconds and comes back
- **THEN** it goes on from its tenth second

#### Scenario: Solo, away for longer
- **GIVEN** the same player
- **WHEN** it is gone for ninety seconds and comes back
- **THEN** it starts from its first bar

#### Scenario: The run ends
- **GIVEN** a march that waits where it was
- **WHEN** the run's loops are stopped, and a new run asks for it
- **THEN** it starts from its first bar

### Requirement: A danger that is far eases
A threat of the island's kind farther than `ease_beyond_tiles` from this peer's player SHALL be far, and every other threat near. After `ease_after_s` of danger with nothing near, the danger stem SHALL be asked down to `ease_level` of its level over `ease_over_s`, and SHALL still have its turn. A near threat SHALL bring it back in full at once. Each peer SHALL count its own.

#### Scenario: Solo, a search on the other side of the cay
- **GIVEN** one offline player on an island where a soldier has searched, thirty tiles from them, for longer than `ease_after_s` and `ease_over_s`
- **WHEN** the soldier comes within `ease_beyond_tiles`
- **THEN** the danger stem, which was at half of its level, is at its level again

#### Scenario: Two friends
- **GIVEN** two players on one island and a soldier who searches beside one of them, far from the other
- **WHEN** the search has lasted longer than `ease_after_s` and `ease_over_s`
- **THEN** whoever has him beside them hears the danger in full, and the other at half

## MODIFIED Requirements

### Requirement: The patrol layer follows the boat in steps
Each peer SHALL ask for the patrol stem at a level set by the nearest patrol boat: growing over its horizon warning to the tuning's horizon level, by distance while it is in sight (full within the near distance, 0 at the far distance), and the tuning's squad level while its squad's dinghy is out. The level SHALL move in the tuning's number of equal steps and SHALL change step only when the raw level is more than the tuning's slack past the edge of the current step. When the last boat is out of reach the stem SHALL stay at its lowest step if a boat will be heard again within `patrol_hold_s`, on its lap or from over the horizon, and for no longer than that; if none will, it SHALL be asked down to 0 at once. While the danger state is on the level SHALL be multiplied by the tuning's factor, which is 0: the danger's music and the patrol's are whole pieces and never sound together. A player riding a crossing, dead or without a body SHALL hear no patrol layer, held or not.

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

#### Scenario: Solo, pushing off
- **GIVEN** one offline player who hears the last of a march
- **WHEN** they board their vessel
- **THEN** the patrol stem is asked down to 0 at once

### Requirement: Loops are set by level
The audio service SHALL set a loop to a level by its id. The loop starts when its level rises above silence, fades between levels over its bank fade time, and stops when set to silence, or waits there if the bank says that it keeps its place ("The march and the conga go on where they were").

#### Scenario: A loop fades in and out
- **GIVEN** the `night` loop is silent
- **WHEN** it is set to full, and later to silence
- **THEN** it rises to full over its fade time, then falls and stops

### Requirement: Raft hit and arrival
- A hit SHALL be heard when the vessel the player rides in a crossing loses integrity to something other than its open leaks, told apart by what struck: `hit_palos` for floating sticks, `hit_rock` for a rock, `hit_big` for a squall or a waterspout, and `raft_hit` for anything else. A route whose vessel is not made of planks SHALL name its own sound, which takes the place of all but `hit_big` (a car's tin, a turtle's shell). The first value a peer sees of a vessel plays nothing.
- `arrival` SHALL play when the player's crossing ends with the player alive, and lower and softer when the current carried the vessel past its island. It SHALL NOT play for the landing that ends the run.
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

### Requirement: Loudhailer
Each time a patrol boat calls out (each new loudhailer line shown over it), every peer SHALL play one sound once: `patrol_alert` at once while the boat is on alert, and `patrol_calm` for any other call, `one_moment_s` later. `patrol_calm` SHALL NOT play if by then any patrol boat of the island is on alert, searching or chasing, nor if an alert was called meanwhile, and calls of several boats in that time SHALL be one. In place of `patrol_calm`, `rowed_off` SHALL play when the boat goes on its way with a player aboard, and `sea_shut` when the call is what ends a sea left open; during the scene of a capture that call plays nothing. The first state a peer sees of a boat plays nothing. The cutter of a crossing keeps `loudhailer`, which has takes that say other words, so that the lines of one pass do not all sound alike.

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

#### Scenario: Solo, one gives up and another hunts
- **GIVEN** a solo player, offline, on an island with two boats, one of them chasing
- **WHEN** the other calls out that all is clear
- **THEN** nothing plays

### Requirement: A tune at a time, with quiet between
Each peer SHALL play the run's calm music one tune at a time: a tune once through, then a rest of the tuning's length, then another. When the place has more than one tune the next SHALL NOT be the one just heard. The first rest of a place SHALL be the tuning's short one. On an island, by day or by night, a tune SHALL NOT be begun while a patrol boat is in its horizon warning or less than `quiet_before_s` from it, nor while one's lap brings it within earshot of the march in less than `heard_after_s`; it SHALL begin as soon as the way is clear. A boat that is here but does neither SHALL hold nothing back, nor SHALL one whose clock stands. A tune that another music stops before `heard_after_s` SHALL count as not heard, so it may be the next. A peer whose own player is dead, gone from the island or without a body SHALL ask for none. The tunes, the rests and which tune belongs where SHALL be data (`vitrola_tuning.tres`), so a new kind of island gets its tune by a row. This SHALL work the same with exactly one player, offline, and SHALL read only state the peer already holds: no synced property, no RPC, nothing written to the session and dice of its own.

#### Scenario: A day ashore, solo
- **GIVEN** one offline player on a reef by day with nothing near
- **WHEN** a long day is stepped through
- **THEN** each tune is asked for once through, a rest between the tuning's least and most follows it, no tune comes twice running, and every tune of the reef is heard

#### Scenario: A dead player
- **GIVEN** a tune playing
- **WHEN** this peer's player dies
- **THEN** it is asked down to 0 and none follows

#### Scenario: Solo, the first island
- **GIVEN** one offline player beside the raft of an island whose one patrol boat comes up as the run begins
- **WHEN** its first lap is over
- **THEN** no tune was asked for before the march, and the first one after it is the island's own, whole

#### Scenario: Solo, stopped in its first bars
- **GIVEN** one offline player who has heard three seconds of a tune
- **WHEN** a danger takes the turn and goes
- **THEN** the same tune is the next

#### Scenario: Solo, a boat a minute
- **GIVEN** one offline player on an island whose three boats come over the horizon a minute apart
- **WHEN** ten minutes pass
- **THEN** no tune is begun there to be stopped by a march

### Requirement: Sounds heard all the time have takes
A one-shot in the sound bank MAY list takes besides its file: other files of the same sound, made by the repository's sound generator from the same recipe, as long and as loud as it. Each time such a sound is asked for, one of them SHALL play, never the one just heard. The steps, the strokes, the work on wood, sand and leaf, and the knock on the raft SHALL have at least three. A loop, and a sound that warns of or announces something, SHALL have none, but for one that speaks: the guards' `loudhailer` SHALL have three, each with other words in the same voice, which its recipe writes out. Asking for a sound SHALL NOT change for whoever asks, and the choice SHALL be made on each peer by the audio service's own dice, so it never changes the simulation. This SHALL work the same with exactly one player, offline.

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

### Requirement: The next act is heard
As the HUD's row of miles shows the name of the next act, and nothing of the shell's fade covers it any more, `act_change` SHALL be heard once.

#### Scenario: Solo, into the next act
- **GIVEN** one offline player who lands on the first island of an act
- **WHEN** the arrival's card leaves and the row shows the act's name
- **THEN** `act_change` is heard once

### Requirement: What goes right is heard
- This peer SHALL hear, once each as it happens: a skill level and a recipe of its own player, an animal new to its album, a way off learned, what the guards kept, a favour done, a companion who joins and one who dies, a feat of the party, and `boss_won` in place of `feat_done` for the feats listed in `boss_feats`. A page of the libreta SHALL sound only when no other news did in the last 0.8 s. A level that a landing gives SHALL wait as "A landing says one thing at a time" says.
- A promise made and one kept SHALL have sounds of their own, and one kept SHALL be heard in place of `back_up`.

#### Scenario: Solo, El Tigre driven off
- **GIVEN** one offline player
- **WHEN** the party's feat `drive_off_el_tigre` is told
- **THEN** `boss_won` is heard once and `feat_done` is not
