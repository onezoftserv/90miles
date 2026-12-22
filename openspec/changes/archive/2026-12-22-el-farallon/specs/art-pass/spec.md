# Spec delta: art-pass

## ADDED Requirements

### Requirement: Stone that is not laid in squares
The inside of rock, cliff and shingle SHALL be drawn from sheets of their own by the four corners of the cell, several variants each: bare limestone with patches of soil and grass, broken teeth with their shade, round pebbles. A cliff or shingle corner SHALL hold its ground's look only when no land of another kind touches it, water not counting, so the ground ends over the bare rock halfway across the cells that border another and runs whole to the sea. With none of its corners held a tile of any of the three is the same bare rock. The cliff SHALL be darker than the rock behind it. Drawing only: the terrain, the fall and every path stay as they are. Solo, offline, the ground is the same as a host's.

#### Scenario: The brink
- **GIVEN** rock, three cells of cliff and the sea, side by side
- **WHEN** they are drawn
- **THEN** the cliff cell beside the rock has teeth on the sea's side only, the other two are all teeth, and the same cell has the same tile on every build

#### Scenario: One player on the rocky key
- **GIVEN** one offline player who lands on the rocky key
- **WHEN** the island is drawn
- **THEN** rock, cliff and pebbles each show from their own sheet, teeth stand on cliff cells alone, and the island's terrain is what the generator made

### Requirement: The cave's chamber is one hollow
At low tide the cave's chamber SHALL be drawn as one hollow with one rim round all its cells, whatever their shape, its floor wet. As the turn is warned the water SHALL show in the hollow, more with each step. At high tide only the island's own sea is drawn there. Drawing only; solo, offline, it is the same.

#### Scenario: A hollow of several cells
- **GIVEN** a chamber of three cells in a row and one below the last
- **WHEN** it is drawn
- **THEN** each cell is open on the sides where the chamber goes on and has the rock's rim on the others

#### Scenario: The water comes
- **GIVEN** the same chamber dry, one offline player beside it
- **WHEN** the tide's warning steps pass
- **THEN** the water in the hollow shows more at each, inside the rim, and after the turn the cells are sea
