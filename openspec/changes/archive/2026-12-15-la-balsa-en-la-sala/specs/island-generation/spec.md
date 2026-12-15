## ADDED Requirements

### Requirement: Set pieces on a drawn island
A hand-drawn layout MAY name the cell of each set piece it may hold (`set_piece_cells`). Every peer SHALL place a set piece's site on its cell when the piece's roll holds: never at run seed 0, never on an island before the piece's `min_island`, else one draw against its `chance` from a generator seeded by the run seed, the island's number in the journey and the piece's id, so every peer places the same pieces with no message and no other roll of the island changes. When a choice of the piece was taken earlier in the run, the site SHALL stand as that choice left it, closed. One player offline: the same.

#### Scenario: The same piece on every peer
- **GIVEN** a host and a client on the village for a run seed whose roll places the living-room raft
- **WHEN** the island loads on both
- **THEN** both have its site on cell (61, 30), and no message about it was sent

#### Scenario: Run seed 0 keeps the island as drawn
- **GIVEN** a solo run at run seed 0 on the village
- **WHEN** the island loads
- **THEN** it has no set-piece site

#### Scenario: The roll moves nothing else
- **GIVEN** the coast cay for run seeds 1 to 40
- **WHEN** the living-room raft is rolled for each seed
- **THEN** each seed draws the same coast cay as before the roll, and the site is placed only after the island is built

#### Scenario: Taken once a run
- **GIVEN** a solo run that took the raft apart on the village and is sent back there after a capture
- **WHEN** the village loads again
- **THEN** its site stands closed, the house is drawn as after the choice, and the panel does not open

### Requirement: The living-room raft
The fishing village SHALL name the living-room raft (`balsa_en_la_sala`, chance 0.6, from island 2) at its middle house's door, so about 60% of runs that draw the village have it. It is a finished raft with the rubber padding, jammed in the house. Its three choices: *Desarmarla*, which lays 3 inner tubes, 2 rope and 2 driftwood at the door; *Tumbar la pared*, which lays the raft whole (escape-routes "A vessel laid whole by a set piece"), makes a noise of 20 tiles at the house and, 40% of the time, reports the party (guardacostas-stealth "A set piece that reports the party"); and *Por la ventana, de canto*, which lays the raft whole and gives +5 morale to each living player within 5 tiles of the one who chose it, and needs a Mecánico among the players within 5 tiles of them who could lend a hand (alive, standing, not captive), or two such players there. One player offline can take it apart, knock the wall down, or, as a Mecánico, take it out the window.

#### Scenario: About 60% of villages
- **GIVEN** run seeds 1 to 400 at island 2
- **WHEN** the living-room raft is rolled for each
- **THEN** it stands on 200 to 280 of them

#### Scenario: Solo takes it apart
- **GIVEN** one offline player at the house's door with the piece open
- **WHEN** they pick *Desarmarla*
- **THEN** 3 inner tubes, 2 rope and 2 driftwood lie by the door, no noise was made, and the piece is closed

#### Scenario: Solo knocks the wall down
- **GIVEN** one offline player who arrived without a raft, the dice set so the report does not fire
- **WHEN** they pick *Tumbar la pared*
- **THEN** a raft at 115 of 115 with the padding lies at the raft site, a noise of 20 tiles was made at the house, no boat was hurried, and the house is drawn with its wall down

#### Scenario: Alone at the window
- **GIVEN** one offline player who is no Mecánico, at the door
- **WHEN** they pick *Por la ventana, de canto*
- **THEN** nothing happens but its refusal line, and the piece stays open

#### Scenario: Two at the window
- **GIVEN** a host and a client 3 tiles apart at the house, neither a Mecánico, who arrived without a raft
- **WHEN** the client picks *Por la ventana, de canto*
- **THEN** the raft lies at the site, no noise was made, and both players gained 5 morale
