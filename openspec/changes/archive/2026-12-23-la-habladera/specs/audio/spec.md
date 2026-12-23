## ADDED Requirements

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

## MODIFIED Requirements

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
