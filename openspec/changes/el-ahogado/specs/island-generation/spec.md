## ADDED Requirements

### Requirement: Set pieces on a ship's shore
A ship's plan MAY name set pieces that lie on the shore beside her (`shore_pieces`). Each whose dice come up SHALL stand on the shore cell nearest the ship's POI: rock or beach with water on one of its four sides, within 20 tiles of the POI on each axis, two tiles or more off the ship's plan, with nothing standing or lying on it or on the cells to its left and right. Every peer SHALL work the cell out from the island as built, so it needs no line in the island's text and moves nothing the generator laid. An island with no ship has none.

#### Scenario: Every seed
- **GIVEN** shipwreck reefs of eight seeds
- **WHEN** their shore pieces are placed
- **THEN** each has the drowned man on dry shore clear of the ship, within 24 steps' walk of her camp

#### Scenario: The same on a client
- **GIVEN** an island read back from its text
- **WHEN** its shore pieces are placed
- **THEN** they stand on the cells the host's do

### Requirement: The drowned man
Set piece `el_ahogado` SHALL lie on every shipwreck reef's shore, once a run: a man lashed to what is left of his raft. *Cover him with stones* SHALL say that it takes an hour and a half and costs Energía, and take 45 s of the clock and 20 Energía from whoever lays the last stone (refused, with its line, below 25), and give 12 Ánimo to each living player within 10 tiles. *Take the packet and go on* SHALL be done at once and cost each living player within 10 tiles 8 Ánimo. Either SHALL give whoever did it *Las cartas de la Yuma*, and Yunior's uncle's watch too while Yunior travels with the party and the run has not given the watch out.

#### Scenario: A lone player covers him
- **GIVEN** one offline player at 90 Energía and 50 Ánimo beside him
- **WHEN** they choose the stones and stand there when 45 s have passed
- **THEN** the letters are in their bag, they are at 70 Energía and 62 Ánimo, and a grave stands there

#### Scenario: A lone player too tired
- **GIVEN** one offline player at 10 Energía
- **WHEN** they choose the stones
- **THEN** it is refused and he lies as he was

#### Scenario: A lone player takes the packet with Yunior along
- **GIVEN** one offline player at 50 Ánimo travelling with Yunior, the watch not found yet
- **WHEN** they take the packet
- **THEN** the letters and the watch are in their bag and they are at 42 Ánimo

#### Scenario: Two players and a joiner
- **GIVEN** a host and a client beside him
- **WHEN** the client covers him and a third player joins later
- **THEN** both saw the grave made, there is one packet between them, and the third finds the grave

### Requirement: A choice's effect with conditions
An effect of a set piece's choice that names conditions SHALL be done only while they hold for the player who chose; the choice's other effects are done as usual. One that reaches the players nearby is read for each of them.

#### Scenario: Solo, without Yunior
- **GIVEN** one offline player travelling alone
- **WHEN** they cover the drowned man
- **THEN** they get the letters and no watch
