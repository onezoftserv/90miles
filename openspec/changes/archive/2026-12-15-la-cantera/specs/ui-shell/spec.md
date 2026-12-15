# Spec Delta

## ADDED Requirements

### Requirement: A hidden creature is seen once it shows
A creature that hides (the scorpion under its stone) SHALL count as seen by the album only once it has shown itself within the album's sight of this peer's player: while it is hidden it is a stone, and the album neither keeps it nor says its line. Once it comes out (it stung someone, or a blow brought it out) within sight, the album keeps it and says its sight line over this peer's player, as for any first sighting. The libreta's note on it counts the watch only while it is out (its note's away state is the hidden one), so its entry is written after 10 unbroken seconds of watching it out, as for any creature (its 15 s out leave room for that). Each peer judges this for its own player from the creature's synced state. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, a stone is not a scorpion yet
- **GIVEN** exactly one offline player who has never seen a scorpion, standing 3 tiles from a hidden one for 20 s
- **WHEN** the album and the libreta look round
- **THEN** the album has not kept the scorpion, no line is said, and the libreta has no scorpion entry

#### Scenario: Solo, it comes out
- **GIVEN** the same player
- **WHEN** they punch the stone and it comes out
- **THEN** the album keeps the scorpion and its sight line is said once
- **WHEN** they stand still 3 tiles from it for 10 s while it is out
- **THEN** the libreta holds the scorpion's entry
