## ADDED Requirements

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
A dead player who walks as a crab is ashore, beside somebody who stayed, whomever they had watched before. For them the run's tunes, the danger, the patrol's march, the beds of the sea and the weather and the motors SHALL be those of the island, and what is near SHALL be measured from where the crab is. They SHALL hear neither the march, the motor, the loudhailer, the siren nor `lost_them` of a cutter on a friend's crossing, nor how that crossing ends. A dead player who watches a friend at sea and is no crab SHALL go on hearing with that friend. Alone there is nobody to be a crab beside, and nothing changes with exactly one player, offline. It SHALL be read from what the peer already draws: no synced property and no RPC.

#### Scenario: A cutter far out
- **GIVEN** three players, of whom one is dead and had watched the second, who has sailed, and walks as a crab beside the third
- **WHEN** a cutter comes for the second, chases them and loses them, and they land
- **THEN** the crab's player hears none of it, and has the island's tune

#### Scenario: A boat of that beach
- **GIVEN** the same crab
- **WHEN** a patrol boat of the island comes near it, and then a soldier runs after somebody beside it
- **THEN** it has the boat's march, and then the danger's tune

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

## MODIFIED Requirements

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

### Requirement: A real threat starts the danger stem
Each peer SHALL work out, from state the host already syncs, whether a real threat is engaged on its own player, and SHALL ask the audio service for the danger stem at its level while its danger state is on, eased as "A danger that is far eases" says, and at 0 while it is off. The danger stem is whichever of the danger's tunes has the turn ("The danger has two tunes"), or the hunt while all there is to fear is people who look ("People who look are heard on tiptoe"). A threat is: a creature in a state the tuning lists as near, within the tuning's reach of the player; a creature in a state the tuning lists as island-wide, anywhere, while the player is not riding a crossing; on the crossing the player rides, a warned shark fin that was not shooed, until the tuning's linger after its strike time; or, there too, a creature within that reach that has bitten and waits to bite again (the tuning's `water_states`), while any rider is in the water. A warning (a raid gathered at its nest, a patrol boat on its lap or on the horizon, a dinghy rowing in) SHALL NOT be a threat. A player who watches a teammate hears that teammate's danger ("Whoever watches hears"), and a crab the beach's ("A crab has the music of the beach"); one who is dead with nobody to watch, or has no body, hears none. This SHALL work the same with exactly one player, offline.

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

### Requirement: The shell's music outlives a run
The title's loop SHALL play under every menu but a group's lobby, which has a loop of its own ("The lobby has a tune of its own"), and both SHALL be silent in a run and under the summary. The summary SHALL start its ending's theme, a lost run's after its falling tune ("The losing tune comes first and then its theme"). A run's end SHALL end the run's loops ("Loops end with the run") and keep the title's, the lobby's and the endings' loops.

#### Scenario: The summary's theme survives the run's end
- **GIVEN** the summary started its ending's theme
- **WHEN** the run's sounds stop
- **THEN** the theme still plays and the run's beds and songs are gone

### Requirement: The first screen does not wait for the sounds
- Opening the sound bank SHALL read no sound file. The bank SHALL name each file by its path, and a check SHALL fail for an entry that holds one.
- As it starts, the game SHALL begin to read the bank's files on a thread of their own, the title's tune first, then the lobby's, which is one press away, then the buttons' sounds, and the endings' music last. The game's own thread SHALL only take over what was read. Nothing else that is made in the background, as the next islands are, SHALL hold the reading up.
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

### Requirement: Whose turn it is
Every score that plays in a run SHALL have a turn in the sound bank, and no other sound SHALL have one. While scores of different turns are asked for at once, only those of the highest turn SHALL be heard; the others SHALL fade out and wait paused where they were until the turn is theirs again. Scores of the same turn SHALL NOT stop one another, so whoever asks for them SHALL ask for one at a time. The order SHALL be, lowest first: the work radio, the run's calm tunes and the night's songs, music somebody nearby plays (the contest's radio, the wedding), a Músico's song, the patrol's marches, the danger's tunes and the hunt, a boss's mambo. A score asked for under the bank's turn level SHALL take nobody's turn. On an island the calm music SHALL stop for the music above it, and SHALL start anew the tuning's breath after that has gone, or as soon after it as "A tune at a time, with quiet between" lets one begin. On a crossing it SHALL wait and go on where it was ("The sea keeps its tune").

#### Scenario: A chase in the middle of a tune
- **GIVEN** one offline player on an island, a tune playing, the radio on at camp and no patrol boat about to come
- **WHEN** the danger stem is asked for
- **THEN** only the danger is heard; when it has gone the radio goes on from where it was, and a tune starts after the breath

#### Scenario: A party far off
- **GIVEN** a tune playing
- **WHEN** the wedding's music is asked for under the turn level
- **THEN** the tune plays on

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
