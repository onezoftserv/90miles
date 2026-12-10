# Spec Delta

## ADDED Requirements

### Requirement: Sabor is the host's
The Sabor meter and the playing song SHALL be host state. The host SHALL tell every other peer the Músico's meter, the song and its seconds left when the song changes, when the meter has moved 2 points (at most once a second) and every 5 s while either is held; a receiver SHALL accept it only from the host, drop a value that is not a finite number or a song the data does not have, and use it for drawing only. A client SHALL never start a song itself: playing is the host-checked item use. Every peer SHALL show the Músico's call over him as a song starts; only the Músico's own peer SHALL draw his Sabor mark. With exactly one player, offline, nothing is sent and the mark and the call show the same.

#### Scenario: The client hears the song
- **GIVEN** a host Músico with Sabor 34 and a client in the run
- **WHEN** the host's player plays the maracas
- **THEN** the client's copy of his Sabor names the son, and calling `play` on that copy starts nothing

#### Scenario: Only the Músico sees his mark
- **GIVEN** a host Músico and a client Mecánico
- **WHEN** both screens draw
- **THEN** the host's screen has the three pips under the Músico and the client's screen has no Sabor mark on any player
