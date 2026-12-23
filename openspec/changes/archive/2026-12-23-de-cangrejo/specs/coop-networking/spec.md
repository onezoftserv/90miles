## ADDED Requirements

### Requirement: Back as a crab
A dead player MAY ask to go on as a crab while a teammate lives ashore, and to stop. The host SHALL keep and move every crab and tell all peers where it is and what it carries, ten times a second. It walks on land and in the shallows, at 4.5 tiles a second, or 3 with a load, within 14 tiles of the nearest living player ashore, and turns up beside them when left more than 20 behind.
- Carry: it takes the loose thing an ánima could nudge, and lays it down, on dry ground, as it was.
- Warn: the ánima's warning at the crab's place, on the same cooldown.
- Joke: every 25 s; the living within 6 tiles gain 3 Ánimo, each at most once in 120 s.

It SHALL change nothing else, and nothing in the world reacts to it. It ends, laying its load down, when its player lives again, drops or leaves, or when nobody living is ashore; a load does not travel to another island. Solo: a dead player's run is over, so there is never a crab.

#### Scenario: Bringing a coconut
- **GIVEN** a dead client walking as a crab beside a loose coconut, and the host's player alive
- **WHEN** they carry it, walk to the host's player and lay it down
- **THEN** on every peer the coconut leaves the ground, rides on the crab and lies by the host's player, as fresh as it was

#### Scenario: A joke
- **GIVEN** a living player with 40 Ánimo 1 tile from the crab
- **WHEN** it jokes twice, 25 s apart
- **THEN** both jokes are read by everybody and the player has 43 Ánimo

#### Scenario: The next island
- **GIVEN** a crab whose player has already come back once this run, carrying a coconut
- **WHEN** the party lands on the next island
- **THEN** the crab is beside a living player there, with nothing on it

#### Scenario: The living, and solo
- **WHEN** a living client asks to be a crab, or a lone player dies offline
- **THEN** there is no crab
