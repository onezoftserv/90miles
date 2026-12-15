# Spec Delta

## MODIFIED Requirements

### Requirement: Riding a current
A route whose `current_tiles_per_s` is above 0 (the tarp sail's trade wind, the Gulf Stream) SHALL be pushed east by it times its drift factor, on any distance band: fully while no living rider is aboard, at 0.25 of it while any rider is aboard (steering), and not at all while a navigator is aboard (a Maestro, a rider with Navegación 2, or a rider carrying both the compass and the charts, read as something that steers (STEER) and something that reads the stream (NAVIGATE_STREAM), so any item with those capabilities counts; the broken compass and the map without north carry neither and never count). From a squall's warning to the end of its blow, a set sail SHALL be pushed at three times the push whatever is aboard. The host keeps the offset, sends it in the play state and records it in the result; it never passes the route's `overshoot_tiles`. A crossing whose offset reaches that line is carried past the island: every living rider loses 30 energy, the riders land on the next island, and the vessel is never beached. Drift never makes a crossing longer. The same holds with exactly 1 player.

#### Scenario: Solo steers the tarp sail
- **GIVEN** one rider aboard the tarp sail with no navigator
- **WHEN** 10 s pass
- **THEN** the drift is 2.5 tiles

#### Scenario: A squall catches the sail
- **GIVEN** one rider with compass and charts aboard the tarp sail, the sail set, a squall warned
- **WHEN** 5 s pass in the squall's window
- **THEN** the drift grows 15 tiles, and stops growing once the sail is furled

#### Scenario: Carried past the island
- **GIVEN** a crossing whose drift reaches its line
- **WHEN** it ends
- **THEN** the result records the line, the rider has 30 less energy, and the next island's raft site is empty
