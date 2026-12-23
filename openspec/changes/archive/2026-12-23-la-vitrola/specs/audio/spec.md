## ADDED Requirements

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

## MODIFIED Requirements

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
