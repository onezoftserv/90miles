## ADDED Requirements

### Requirement: Things picked up in a row climb a scale
- `pickup` SHALL be played at the pitch and level of its place in a run of pick-ups. One heard within `pickup_run_s` of the last is the next of `pickup_steps` (semitones over the first) and `pickup_step_db` softer than the step under it. Past the last step it SHALL stay there. After a longer pause it SHALL start from the bottom again.
- Each run SHALL be tuned once, up to `pickup_spread` off the file's pitch, by the listener's own dice, and no step of it SHALL have a pitch of its own besides.
- What comes into the bag at one moment SHALL be one blip and one step, however many things it is. What is not heard as a pick-up (a thing a friend threw, a thing taken out, one sooner than the bank lets the sound repeat) SHALL take no step.
- The pause SHALL be counted in the player's seconds, whatever the world's own clock does.
- Only the listener's own bag counts. The scale writes nothing to the session, adds no synced property or RPC, draws none of the game's random numbers, and is the same solo and offline.
- The bank SHALL say what is wrong with a scale that does not start at 0 or does not go up.

#### Scenario: Solo, the raft's locker emptied
- **GIVEN** one offline player at a raft's locker with six stacks in it
- **WHEN** they take them out one after another, less than half a second apart
- **THEN** six blips are heard, each higher than the last, the sixth an octave over the first and 5 dB softer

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
- Every take of the sounds listed in `all_the_time` in `tools/audio/mix.json`, and of every sound with `takes` takes or more, SHALL have at most `max_share` of its energy over `over_hz`. A sound the game plays higher than its file SHALL be measured as high as it goes (`raised`). `mix.py --check` SHALL name the sounds that have more, and the audio tools' tests SHALL run it.
- What is heard hundreds of times a run (a step on a kind of ground, a stroke, the tick of a work, a menu's tick) SHALL be on that list when it is added to the game.
- A step in the brush SHALL be heard no louder than one on sand by whoever takes it, at the same gait.

#### Scenario: Solo, off the beach and into the brush
- **GIVEN** one offline player who walks on sand
- **WHEN** they walk on into scrub or a hammock
- **THEN** their steps rustle, and are no louder than on the sand

#### Scenario: A new sound with a hiss
- **GIVEN** a sound with four takes, one of them with half its energy over 4 kHz
- **WHEN** `mix.py --check` runs
- **THEN** it fails and names the sound and that take

### Requirement: What tires can be looked up
The report of a mixed run (`tools/audio/run_mix.py`) SHALL give, for each one-shot, how many times a minute it was heard and its sharpness, and SHALL list the ten with the most of times a minute, loudness and sharpness together. It SHALL say what that measure is and what it is not.

#### Scenario: Solo, a run by the bot
- **GIVEN** the log of a whole run played alone by the bot
- **WHEN** it is mixed
- **THEN** the report ends with the ten sounds that tire most, the first of them at 100
