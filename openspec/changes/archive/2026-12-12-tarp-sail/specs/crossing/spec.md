# Spec Delta

## ADDED Requirements

### Requirement: Riding a current
A route whose `current_tiles_per_s` is above 0 (the tarp sail's trade wind, the Gulf Stream) SHALL be pushed east by it times its drift factor, on any distance band: fully while no living rider is aboard, at 0.25 of it while any rider is aboard (steering), and not at all while a navigator is aboard (a Maestro, a rider with Navegación 2, or a rider carrying both the compass and the charts; the broken compass and the map without north never count). From a squall's warning to the end of its blow, a set sail SHALL be pushed at three times the push whatever is aboard. The host keeps the offset, sends it in the play state and records it in the result; it never passes the route's `overshoot_tiles`. A crossing whose offset reaches that line is carried past the island: every living rider loses 30 energy, the riders land on the next island, and the vessel is never beached. Drift never makes a crossing longer. The same holds with exactly 1 player.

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

## MODIFIED Requirements

### Requirement: Coast drift
On coast crossings the crossing SHALL record a drift offset of 0 tiles for every route with no current of its own (`current_tiles_per_s` 0: the raft, the swim, the carriers): the Gulf Stream rule of Steering and current applies only to mid and far crossings, which are not built yet, and paddling never adds to the drift. A route that rides a current drifts by "Riding a current" on any band. The same holds with exactly 1 player.

#### Scenario: Solo coast raft has no drift
- GIVEN a 1-player raft crossing from the sandbar
- WHEN it ends
- THEN its result records a drift offset of 0 tiles

#### Scenario: Solo paddles and still records no drift
- **GIVEN** a 1-player raft crossing from the sandbar whose player paddled to 6 tiles east of the line and stayed there to the end
- **WHEN** it ends
- **THEN** its result records a drift offset of 0 tiles
