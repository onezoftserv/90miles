# Spec Delta

## ADDED Requirements

### Requirement: Lashings that hold
A raft that set out whole SHALL NOT be lost to the lashing wear alone (la-travesia "Lashing wear on arrival"). A raft is whole when the integrity it set out with is at least `lashing_hold_fraction` (0.9) of its maximum, fittings included. For such a raft the wear stops at `lashing_wear_floor` (10), or at what the crossing left when that is less; above the floor the wear is unchanged. A raft that set out with less, or whose starting integrity is not known, wears to 0 and is lost as before, and a raft the sea itself brought to 0 is lost whatever it set out with. The crossing's result carries what the raft set out with. Both numbers are in `crossing_tuning.tres`; a 0 in either turns the rule off. With exactly 1 player the same holds.

#### Scenario: Solo, a whole raft takes a rock and a squall
- **GIVEN** a 1-player run whose raft sets out from island 5 (stage 3) at 100 of 100 and ends the crossing at 30
- **WHEN** the player arrives on island 6
- **THEN** the beached raft is at 10

#### Scenario: A raft that set out mended to 80
- **GIVEN** a raft that sets out from island 5 at 80 of 100 and ends the crossing at 30
- **WHEN** the party arrives
- **THEN** no raft is beached

#### Scenario: Less than the floor
- **GIVEN** a raft that set out whole and ends its crossing at 4
- **WHEN** the party arrives
- **THEN** the beached raft is at 4

#### Scenario: A fitted raft
- **GIVEN** a raft whose maximum is 115
- **WHEN** it sets out at 104, and another time at 103
- **THEN** the first counts as whole and the second does not
