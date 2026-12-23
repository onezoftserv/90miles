## ADDED Requirements

### Requirement: The card of a spent keepsake
The card of a keepsake that gives a free revive SHALL say, once that revive stood its holder up this run, the keepsake's own spent words ("Ya te levantó una vez en este viaje. De aquí pa'lante, cuídate tú.") in place of what it does. The host SHALL keep for the rest of the run that the revive was spent, also in a run kept for later, and in co-op tells the saved player's own peer with the line it already sends. A line about the fall it saved them from (off a cliff, through a rotten plate) SHALL wait until the medal's own line has been read. The words are the keepsake's data in Spanish and English. Any other keepsake's card does not change.

#### Scenario: Solo, before and after
- **GIVEN** exactly one player, offline, carrying the Medalla
- **WHEN** they read its card, are stood up by it, and read it again
- **THEN** the first card says it stands them up once a run, and the second that it already did

#### Scenario: Solo, a fall
- **GIVEN** exactly one player, offline, carrying the Medalla, with 8 of Salud
- **WHEN** they step off a cliff and the medal stands them up
- **THEN** the notice row says the medal did, and that they fell only after it

#### Scenario: A client's card
- **GIVEN** a host and a client who carries the Medalla
- **WHEN** the medal stands the client's player up
- **THEN** the card on the client's screen says that it already did

#### Scenario: Another day
- **GIVEN** exactly one player, offline, who left the run for later after the medal worked
- **WHEN** it goes on
- **THEN** the card still says it is spent
