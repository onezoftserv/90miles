## ADDED Requirements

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
