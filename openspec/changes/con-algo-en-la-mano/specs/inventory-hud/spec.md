## ADDED Requirements

### Requirement: The land side says where she sails from
While this player's goal row says to set off, and the raft would go for them, the prompt of a built raft's work point SHALL add the line "Pa' zarpar, súbete a la balsa." ("To set off, get on the raft."), because the launch answers only on the raft. It is not there while the raft is loose or refuses another trip, while the goal is to wait for the dark or for the hurricane, nor at the launch itself. Solo the same.

#### Scenario: Solo, ready to go
- **GIVEN** one offline player at night on the land side of a beached raft at 100 of 100, with the goal to set off
- **WHEN** the prompt is drawn
- **THEN** it is the raft's work with "Pa' zarpar, súbete a la balsa.", and once they stand on the raft it is "[E] Zarpar en la balsa" without that line

#### Scenario: Solo, she needs mending
- **GIVEN** the same player with the raft at 40 of 100, and then at 10
- **WHEN** the prompt is drawn on the land side
- **THEN** the line is not there

## MODIFIED Requirements

### Requirement: Choosing a recipe
The list's highlight SHALL move with the up and down arrows, D-pad up and down, the mouse wheel and the pointer; interact (E, gamepad A) or a click chooses the highlighted row. Choosing sends the craft request for that recipe and bench to the host, which starts the craft or places the site, and closes the list. At the bench a row is dimmed exactly when choosing it now would be refused: an item recipe missing an input or a tool, a build-site recipe with none of its materials in the player's bag, and a build-site recipe whose site is still unfinished on the island. A build with some of its materials carried is not dimmed: its site takes them bit by bit. A dimmed row at the bench is refused on this peer with a Spanish reason: nothing is sent and the list stays open. Solo the same.

#### Scenario: Missing materials
- **GIVEN** a solo player at a workbench missing one input of a workbench recipe
- **WHEN** they choose that recipe
- **THEN** "Te faltan materiales." shows, nothing is sent, nothing is consumed and the list stays open

#### Scenario: Solo places a fire site
- **GIVEN** a solo player at the hut's workbench with 1 driftwood in the bag, standing on the centre of a free land cell that is not the bench's
- **WHEN** they open the list, highlight "Fogata" and press E
- **THEN** the list closes, an empty fire site lies on their cell and the prompt reads "[E] Construir Fogata"

#### Scenario: Solo, nothing for a fire
- **GIVEN** a solo player at the hut's workbench with an empty bag
- **WHEN** they open the list and choose "Fogata", and then "Recogedor de lluvia"
- **THEN** both rows are dimmed, "Te faltan materiales." shows each time, no site appears and the list stays open with what each one takes in sight

#### Scenario: A client places a site
- **GIVEN** a host and a client at the workbench, the client with 1 driftwood in the bag
- **WHEN** the client chooses "Recogedor de lluvia"
- **THEN** the host places the site, and both peers show it at the same place

#### Scenario: A second fire site
- **GIVEN** a solo player who placed a fire site and has not finished it
- **WHEN** they choose "Fogata" again
- **THEN** its row was dimmed, "Eso ya está en obra." shows, no craft request is sent, no second site appears and the list stays open
