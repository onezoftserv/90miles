## ADDED Requirements

### Requirement: A noise with a sound is heard on every screen
The creature cues' tuning SHALL map noise sources to one-shot sounds of the standard bank (the botija's `botija` to `botija_note`). When a noise whose source the map names is made on the host's world bus, the host SHALL tell every peer its place and source, once, and each peer, the host included, SHALL play the mapped sound placed from its own player as the world's cues are (at the bank level within the near distance, fading to the far level at the hearing distance, nothing beyond). A noise whose source the map does not name is told to nobody. The message changes nothing in the simulation: no meter, item, creature or patrol reads it. With exactly 1 player, offline, the lone player hears the sound from their own noise, with no message sent.

#### Scenario: Solo hears their own note
- **GIVEN** one offline player who plays the botija at a lit fire
- **WHEN** the note's noise is made
- **THEN** `botija_note` is played once on their screen, at its bank level

#### Scenario: A client hears the host's note, and a far one does not
- **GIVEN** a host playing the botija, a client 3 tiles away and a second client beyond the hearing distance
- **WHEN** the note's noise is made
- **THEN** the first client plays `botija_note` once and the second plays nothing; a noise with an unmapped source (the guamo's) reaches neither client
