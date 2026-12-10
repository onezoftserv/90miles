# Spec Delta

## ADDED Requirements

### Requirement: A background's manía
Each background SHALL have exactly one mild drawback in its data. A meter manía (`meter_drain_per_min`) takes that many extra points a real minute from the named meter while the player is on an island and standing (not down, captive, taken or dead); the host applies it. A work manía (a BUILD_SPEED or REPAIR_SPEED modifier below 1) makes that player's bench and building work, or their raft mends, take longer by that factor. A player with no background has none. The manía applies to a lone offline player as to anyone; it needs no teammate.

#### Scenario: A solo Mecánico sweats
- **GIVEN** one offline Mecánico standing on an island
- **WHEN** 60 s pass
- **THEN** they have lost 0.6 more thirst than a player with no background would

#### Scenario: A Médico mends slower, and only mends
- **GIVEN** a Médico and the 10 s mend and the 20 s rope twist
- **WHEN** their times are read
- **THEN** the mend takes 13.3 s and the twist 20 s
