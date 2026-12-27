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

## MODIFIED Requirements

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
