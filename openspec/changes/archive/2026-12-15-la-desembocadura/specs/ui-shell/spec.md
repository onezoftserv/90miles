# Spec Delta

## ADDED Requirements

### Requirement: The bull shark in the album and the libreta
The bull shark SHALL have, in Spanish and English, an album sight line said the first time a player ever sees one, a codex description and a codex hint naming its counters (company within 5 tiles, the bank before the circle ends, any noise that reaches it). Its libreta note is written after 10 s of watching it unseen, which does not count while it circles or strikes; with the note in use, a mark shows over a bull shark while it circles. The same holds for one offline player.

#### Scenario: Solo, the line and the note
- **GIVEN** exactly one offline player who has never seen a bull shark, standing still on the river's bank 3 to 6 tiles from one that patrols
- **WHEN** they watch it for 10 s
- **THEN** the album says its line once and the libreta writes its note and puts it in use

#### Scenario: Solo, the note's mark
- **GIVEN** the same player with the bull shark's note in use, swimming alone in the river
- **WHEN** the bull shark comes and circles them
- **THEN** a mark shows over it while it circles, and none while it patrols or comes on
