# Spec Delta

## ADDED Requirements

### Requirement: Day birds and rain
Each peer SHALL play a day birds bed while its player is on an island and the weather is not a squall: at the bank's day level by day, at its edge level at dawn and dusk, and not at night. It SHALL play a rain bed at the bank's rain level in every squall, on an island and at sea.

#### Scenario: Day to night
- **GIVEN** a solo player on an island by day in calm weather
- **WHEN** the night falls
- **THEN** the birds bed goes from its day level to 0 and the night bed comes up

#### Scenario: A squall
- **GIVEN** the same player
- **WHEN** a squall blows
- **THEN** the rain bed is at its level and the birds bed is at 0

### Requirement: Boss and night music
While a boss's bar shows for this peer's player, the boss stem SHALL play and the danger, patrol and calm stems SHALL be at 0. The calm stem SHALL be the night stem and play only at night on an island when no danger plays.

#### Scenario: The tiger near
- **GIVEN** a solo player and the tiger shark 5 tiles away, its bar shown
- **WHEN** the music is read
- **THEN** the boss stem is at its level and the danger stem at 0; with the tiger 40 tiles away the boss stem is at 0

### Requirement: Effects duck the beds
The Ambiente bus SHALL carry a compressor keyed to the Efectos bus, so loud effects press the beds and music down for a moment.

#### Scenario: The duck is there
- **GIVEN** the game's buses
- **WHEN** they are made
- **THEN** the Ambiente bus has one compressor whose sidechain is Efectos

### Requirement: Every sound sits in a mix tier
Every sound of the sound bank SHALL be in exactly one tier of `tools/audio/mix.json` and play within the tier's tolerance of its target loudness (its file's loudest 50 ms window plus its bank level).

#### Scenario: The tracked bank
- **GIVEN** the tracked bank and files
- **WHEN** `tools/audio/mix.py --check` runs
- **THEN** it reports nothing and exits 0
