# audio delta

## MODIFIED Requirements

### Requirement: A noise with a sound is heard on every screen
The creature cues' tuning SHALL map noise sources to one-shot sounds of the standard bank (the botija's `botija` to `botija_note`, the conch horn's `conch_horn` to `guamo`). When such a noise is made on the host's world bus, the host SHALL tell every peer its place and source, once, and each peer, the host included, SHALL play the mapped sound placed from its own player as the world's cues are, and nothing beyond the hearing distance. Any other noise is told to nobody. Nothing in the simulation reads the message. A lone offline player hears their own, with no message sent.

#### Scenario: Solo hears their own note
- **GIVEN** one offline player who plays the botija at a lit fire
- **WHEN** the note's noise is made
- **THEN** `botija_note` is played once on their screen, at its bank level

#### Scenario: A client hears the host's note, and a far one does not
- **GIVEN** a host playing the botija, a client 3 tiles away and a second client beyond the hearing distance
- **WHEN** the note's noise is made
- **THEN** the first client plays `botija_note` once and the second plays nothing; a noise with an unmapped source reaches neither client

#### Scenario: Solo, the conch horn sounds
- **GIVEN** one offline player with a conch horn
- **WHEN** they blow it
- **THEN** `guamo` is played once on their screen

#### Scenario: A teammate hears the horn
- **GIVEN** a host who blows the conch horn, a client 6 tiles away and another 56 tiles away
- **WHEN** the noise is made
- **THEN** the first client plays `guamo` once and the second plays nothing
