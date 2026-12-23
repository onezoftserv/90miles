## ADDED Requirements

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
The pick-up, `sea_open`, `sea_shut` and `night_near` SHALL be made of notes that the scale of the march (`music_patrol`) and that of the danger (`music_danger`) share, and SHALL NOT follow the key. The pick-up SHALL NOT have the same two notes as `use_done`. A run of pick-ups SHALL be tuned no further off than a fifth of a semitone.

#### Scenario: Solo, a stick picked up with the patrol near
- **GIVEN** one offline player with the danger music on
- **WHEN** they pick up a stick
- **THEN** `pickup` is heard at its own pitch, within a fifth of a semitone, and it is D and G

### Requirement: The losing tune comes first and then its theme
- A summary that is to play `lost_tune`, over its scene or at the end of the telling, SHALL ask for its ending's theme when the tune's file is over, and not before. Every other summary SHALL ask for its theme as it comes up.
- When a page or a window is opened over the summary before the tune has begun, the theme SHALL be asked for at that moment, and the tune SHALL NOT be heard any more.
- A summary that has gone, before the tune or during it, SHALL ask for no theme.
- Each peer has its own summary, and the same holds solo and offline.

#### Scenario: Solo, a lost run
- **GIVEN** one offline player whose death ends the run
- **WHEN** the summary has told what was won and `lost_tune` begins
- **THEN** no other music is playing, and `ending_lost` is asked for once, seven seconds later

#### Scenario: Solo, sent back
- **GIVEN** one offline player whose run ends with the scene of those who are sent back
- **WHEN** `lost_tune` falls over the scene at 2.4 s
- **THEN** `ending_devuelto` is asked for when it is over

#### Scenario: Solo, out before it is over
- **GIVEN** one offline player whose summary is playing `lost_tune`
- **WHEN** they go back to the title
- **THEN** `ending_lost` is never asked for

#### Scenario: Solo, a landing
- **GIVEN** one offline player who lands
- **WHEN** the summary comes up
- **THEN** `landing_tune` and the ending's theme are asked for at once, as before

## MODIFIED Requirements

### Requirement: Loops end with the run
Every loop of a run SHALL end when its run ends, however it ends: death, the run summary, abandoning the run, or the host being lost. From that moment nobody asks for it, it takes no turn and its level reads 0, and it SHALL go out over `run_out_s` and not be cut. A run that begins before that SHALL have loops of its own. When everything is stopped at once, what is on its way out SHALL stop too.

#### Scenario: Solo death silences the sea
- **GIVEN** a solo run, offline, at night with the `sea` and `night` loops playing
- **WHEN** the player dies and the run summary shows
- **THEN** no loop of the run is asked for, and after a second and a half none is heard

### Requirement: The shell's music outlives a run
The title's loop SHALL play under every menu and be silent in a run and under the summary. The summary SHALL start its ending's theme, a lost run's after its falling tune ("The losing tune comes first and then its theme"). A run's end SHALL end the run's loops ("Loops end with the run") and keep the title's and the endings' loops.

#### Scenario: The summary's theme survives the run's end
- **GIVEN** the summary started its ending's theme
- **WHEN** the run's sounds stop
- **THEN** the theme still plays and the run's beds and songs are gone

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

### Requirement: A run's end is told in order
- What a run's summary has to say SHALL be heard one thing after another: the bells of the death that ended the run, the cheer of a record, each prize with its row, a higher level, and the tune of a lost run (`lost_tune`) last.
- Nothing of it SHALL come out while the fade of the run's end, a scene, a page or a window is over the summary. After a death that ended the run the first of it SHALL come no sooner than `BELLS_S`, also with "Reducir destellos", which only makes the prizes come together. A run that ended with a landing, a stay or a dropped line SHALL NOT wait for bells.
- The tune SHALL be heard once, `lost_after_s` after the last thing told, `lost_after_big_s` after a big prize, or as the bells end when there was nothing to tell. A run with a scene before its summary SHALL have it over the scene in its place. It SHALL NOT be heard for a run that landed or stayed, for one cut by a dropped line when the listener's own player was alive, nor once a page or a window has been opened over the summary before it began.
- A press that brings out at once all that was still to come SHALL be heard as one strum ("Prizes are counted out loud"), and the level and the tune SHALL still wait for the bells and the cheer.
- Each peer SHALL hear the end of its own run, from its own summary. These sounds write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and are the same solo and offline.

#### Scenario: Solo, two prizes and a level
- **GIVEN** one offline player whose death ends a run that won two small prizes and a level
- **WHEN** the summary comes up
- **THEN** `died` rings alone, `prize` is first heard at 2.4 s and then with each row, once more and higher for the level, and then `lost_tune`, and nothing of it twice

#### Scenario: Solo, nothing won
- **GIVEN** one offline player whose death ends a run that won nothing
- **WHEN** the summary comes up
- **THEN** `lost_tune` answers the bells at 2.4 s, and nothing else is heard

#### Scenario: The host is gone
- **GIVEN** a guest whose player is alive
- **WHEN** the host's line drops for good and the summary comes up
- **THEN** `lost_tune` is not heard

#### Scenario: Solo, a page over the summary
- **GIVEN** one offline player who opens a page over the summary before the prizes are out
- **WHEN** they read it for a while and close it
- **THEN** the ending's theme began with the page, the rest of the prizes are heard after they close it, and `lost_tune` is not

#### Scenario: Solo, a press for all of it
- **GIVEN** one offline player whose lost run won four small prizes, one of them out
- **WHEN** they press to see the rest
- **THEN** `prize` is heard three times, `strum_gap_s` apart and each higher than the last, then once for the level, and then `lost_tune`
