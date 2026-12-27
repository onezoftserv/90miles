## ADDED Requirements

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
A place of the calm music that has more than one tune of its own SHALL open with one of them by turns, and the others SHALL be among those that follow. The turn SHALL be the number that the run has, or will have, in the log of this peer's own profile, which SHALL only be read. So each run that is counted SHALL turn it, and one that is not SHALL NOT: a run given up on the first island with the player alive, and a run left for later. A run that was counted as it stood and goes on SHALL keep its number, and so its order. A new run with the same seed SHALL be another run. Each peer SHALL go by its own profile. Where a tune was stopped before `heard_after_s` it SHALL still be the one that opens.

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

## MODIFIED Requirements

### Requirement: What is heard all over a run fits its music as it is
The pick-up, `sea_open`, `sea_shut` and `night_near` SHALL be made of notes that the scale of the march (`music_patrol`) and that of the danger (`music_danger`) share, and SHALL NOT follow the key. Over the danger's second tune (`music_danger_mozambique`, in B minor) the C and the F of `sea_open` and `sea_shut` are outside the scale, and that is accepted. The pick-up SHALL NOT have the same two notes as `use_done`. A run of pick-ups SHALL be tuned no further off than a fifth of a semitone.

#### Scenario: Solo, a stick picked up with the patrol near
- **GIVEN** one offline player with the danger music on
- **WHEN** they pick up a stick
- **THEN** `pickup` is heard at its own pitch, within a fifth of a semitone, and it is D and G

### Requirement: A real threat starts the danger stem
Each peer SHALL work out, from state the host already syncs, whether a real threat is engaged on its own player, and SHALL ask the audio service for the danger stem at its level while its danger state is on, eased as "A danger that is far eases" says, and at 0 while it is off. The danger stem is whichever of the danger's tunes has the turn ("The danger has two tunes"), or the hunt while all there is to fear is people who look ("People who look are heard on tiptoe"). A threat is: a creature in a state the tuning lists as near, within the tuning's reach of the player; a creature in a state the tuning lists as island-wide, anywhere, while the player is not riding a crossing; or, on the crossing the player rides, a warned shark fin that was not shooed, until the tuning's linger after its strike time. A warning (a raid gathered at its nest, a patrol boat on its lap or on the horizon, a dinghy rowing in) SHALL NOT be a threat. A player who watches a teammate hears that teammate's danger ("Whoever watches hears"); one who is dead with nobody to watch, or has no body, hears none. This SHALL work the same with exactly one player, offline.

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

### Requirement: A danger that is far eases
A threat of the island's kind farther than `ease_beyond_tiles` from this peer's player SHALL be far, but not while a boat's light is on that player in plain view, and every other threat near. After `ease_after_s` of a tune of the danger with nothing near, it SHALL be asked down to `ease_level` of its level over `ease_over_s`, and SHALL still have its turn, whichever tune has it by then. A near threat SHALL bring it back in full at once. The hunt SHALL NOT ease, and the seconds in which it plays SHALL NOT count. Each peer SHALL count its own.

#### Scenario: Solo, a search on the other side of the cay
- **GIVEN** one offline player on an island where a soldier has searched, thirty tiles from them, for longer than `ease_after_s` and `ease_over_s`
- **WHEN** the soldier comes within `ease_beyond_tiles`
- **THEN** the danger stem, which was at half of its level, is at its level again

#### Scenario: Solo, a raid on the other side of the cay
- **GIVEN** one offline player on an island where a raid has marched, thirty tiles from them, for longer than `ease_after_s` and `ease_over_s`
- **WHEN** a raider comes within `ease_beyond_tiles`
- **THEN** the danger's tune, which was at half of its level, is at its level again

#### Scenario: Two friends
- **GIVEN** two players on one island and a raider that marches beside one of them, far from the other
- **WHEN** that has lasted longer than `ease_after_s` and `ease_over_s`
- **THEN** whoever has it beside them hears the danger in full, and the other at half

### Requirement: Whose turn it is
Every score that plays in a run SHALL have a turn in the sound bank, and no other sound SHALL have one. While scores of different turns are asked for at once, only those of the highest turn SHALL be heard; the others SHALL fade out and wait paused where they were until the turn is theirs again. Scores of the same turn SHALL NOT stop one another, so whoever asks for them SHALL ask for one at a time. The order SHALL be, lowest first: the work radio, the run's calm tunes and the night's songs, music somebody nearby plays (the contest's radio, the wedding), a Músico's song, the patrol's marches, the danger's tunes and the hunt, a boss's mambo. A score asked for under the bank's turn level SHALL take nobody's turn. The calm music SHALL stop for the music above it, and SHALL start anew the tuning's breath after that has gone, or as soon after it as "A tune at a time, with quiet between" lets one begin.

#### Scenario: A chase in the middle of a tune
- **GIVEN** one offline player, a tune playing, the radio on at camp and no patrol boat about to come
- **WHEN** the danger stem is asked for
- **THEN** only the danger is heard; when it has gone the radio goes on from where it was, and a tune starts after the breath

#### Scenario: A party far off
- **GIVEN** a tune playing
- **WHEN** the wedding's music is asked for under the turn level
- **THEN** the tune plays on

### Requirement: The march and the conga go on where they were
The bank SHALL be able to say of a loop how many seconds it keeps its place (`keeps_place_s`). Such a loop that has faded out SHALL wait where it was for that long, and when it is asked for again in that time it SHALL go on from there. After that time its place SHALL be lost, and whichever of them is asked for next ("The danger has two tunes") SHALL start from its first bar. While it waits it SHALL count as not playing. When the loops are stopped, as they are at the end of a run, nobody's place SHALL be kept. All the danger's tunes, the hunt and all the patrol's marches SHALL keep theirs. The calm tunes and the radio's programmes SHALL NOT, for somebody counts their length from the first bar.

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

### Requirement: The music never changes the simulation
The danger state and the patrol layer SHALL read synced state only and SHALL write nothing to the session, its bodies, creatures or crossings, add no synced property or RPC and draw none of the game's random numbers. Which of its tunes a run begins with is this peer's own dice ("The danger has two tunes").

#### Scenario: Thirty seconds of danger
- **GIVEN** a solo run with a crab chasing and a boat on alert, both held still
- **WHEN** the music runs for 30 s
- **THEN** the boat's, the crab's and the player's state are unchanged, and the game's next random number is the one that it would have been
