# Spec Delta

## ADDED Requirements

### Requirement: The iguana in the album and the libreta
The iguana SHALL have an album sight line said the first time a player ever sees one (the bestiary's note that it has seen more rafts than you have), a codex description and a codex hint that names the counter (from behind, at noon; never cornered against the water), in Spanish and English. It has a libreta note written after 10 s of watching it unseen, which does not count while it flees, cowers or is at bay. The note's perk marks an iguana on the watcher's screen while it basks. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, the note marks the noon
- **GIVEN** exactly one offline player who has watched an iguana unseen for 10 s, so its note is in use
- **WHEN** an iguana basks at noon within their sight
- **THEN** a mark shows over it, and none shows while it rests outside noon
