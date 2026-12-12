## ADDED Requirements

### Requirement: Behaviour never reads an object id
A creature's behaviour SHALL depend only on the run's seed, its data and the game state, never on an engine object id, which shifts with anything created before it. An object id MAY be used only as an identity key (in a set or a map). The man o' war's wander pace SHALL come from its spawn name (the session's creature serial). So a seed plays the same run whatever else the process made first. With exactly 1 player the same holds.

#### Scenario: Two jellies, one wander
- **GIVEN** two man o' war spawned one after the other at the same cell with the same name, so with different object ids
- **WHEN** each drifts for 20 s with nothing near
- **THEN** both take the same path

#### Scenario: A seed replays
- **GIVEN** the run bot's careful solo player on seed 20
- **WHEN** the run is played by `test_run_bot.gd` and by a traced replay in another test file
- **THEN** both play the same run, island by island
