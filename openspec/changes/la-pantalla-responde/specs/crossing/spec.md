## ADDED Requirements

### Requirement: A called danger is marked
While a danger that asks something has the crossing's row, the row's window SHALL have the alert red for its edge. When the danger is a rock, debris or a waterspout, a red flag at the end of the window on the side to row SHALL hold three chevrons that point that way, one of them lit at a time and the light walking outward, faster in the last 1.5 s before it lands. The chevrons and the words of the line SHALL always name the same side. A danger called since the last one told SHALL slide into the row within about a tenth of a second; other lines only pop in, and a line that ends thins out. News, a rock that has already hit included, has no red edge. The flag SHALL cover no word of the line. With "Reducir destellos" on, the edge and the three lit chevrons hold still. What the row says, when and for how long SHALL not change. Drawing only; each peer draws it from what it holds, and a solo player offline sees the same.

#### Scenario: Solo, a rock ahead
- **GIVEN** a solo player, offline, on a raft with a rock on its course that is rounded by the east
- **WHEN** the rock is called
- **THEN** "¡Piedra al frente! ¡Rema pa' la derecha!" slides into the row under a red edge, with the chevrons walking east at its right end

#### Scenario: Solo, the way round is west
- **GIVEN** the same player with a rock that is rounded by the west
- **WHEN** it is called
- **THEN** the flag stands at the left end of the window and its chevrons point west

#### Scenario: Solo, a fin
- **GIVEN** a solo player, offline, on a raft
- **WHEN** a fin is called on the west side
- **THEN** its line has the red edge and no chevrons, because it asks to shoo the shark and not to row

#### Scenario: Solo, it hit
- **GIVEN** a solo player, offline, whose raft was just hit by a rock
- **WHEN** the row says so
- **THEN** the line has no red edge

#### Scenario: Reduced flashes
- **GIVEN** a solo player, offline, with "Reducir destellos" on and a rock called
- **WHEN** the row is drawn for 2 s
- **THEN** the three chevrons are lit all the time and the edge does not change
