# ui-shell (el-mapa)

## MODIFIED Requirements

### Requirement: Run menu
The run menu SHALL offer "Seguir", "Libreta" (libreta-page, "Libreta page"), "Mapa" (el-mapa, "The map page"), "Ajustes", "Controles" and "Abandonar viaje", with "Seguir" focused when it opens. Its tab reads "Pausa" in solo and "Menú" in co-op, where a line under it says "La partida sigue.". "Ajustes" and "Controles" open inside it in the dark run look, and Ajustes holds every setting but the name. Esc and the gamepad back button close one layer: an open view, else the menu. Solo and co-op show the same buttons.

#### Scenario: Solo menu
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player presses Esc
- **THEN** the menu shows "Pausa" and the six buttons with "Seguir" focused, and the simulation is frozen

#### Scenario: Co-op menu
- **GIVEN** a host with a client in a run
- **WHEN** the host presses Start on the gamepad
- **THEN** the host's menu shows "Menú", the line "La partida sigue." and the same six buttons, and nothing pauses

#### Scenario: Settings from a run
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Ajustes" and ticks "Reducir destellos"
- **THEN** the setting is saved and applies at once, the view is a dark window with no name field, and Esc returns to the menu with "Ajustes" focused

#### Scenario: Esc closes one layer
- **GIVEN** a solo run with the run menu open on "Controles"
- **WHEN** the player presses Esc twice
- **THEN** the first press returns to the menu and the second closes it and resumes the run

#### Scenario: Seguir
- **GIVEN** a solo run with the run menu open
- **WHEN** the player picks "Seguir"
- **THEN** the menu closes and the run goes on from where it stopped

### Requirement: Controles card
A Controles card SHALL list each control with its keyboard key and its gamepad button, read from the input map when it opens: moving, running, crouching and diving, interacting, using the item, giving an item (coop-hands), picking an item, the crafting list, quick chat, the menu, the map (el-mapa: its key, with no gamepad button, since a gamepad opens it from the menu) and fullscreen. It opens from the title on paper and from the run menu in the dark run look. Esc, the gamepad back button and "Volver" close it. On the title quick chat and giving an item are marked "(en grupo)", and a solo run leaves both out.

#### Scenario: The card in a solo run
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Interactuar" with "E" and "A", "Menú" with "Esc" and "Start", no quick chat row and no give row, in a dark window inside the 640×360 view

#### Scenario: The give row in co-op
- **GIVEN** a host with a client in a run and the run menu open
- **WHEN** the host picks "Controles"
- **THEN** the card shows "Dar objeto" with "G" and "Y" under "Usar objeto"

#### Scenario: The card follows the bindings
- **GIVEN** the interact action bound to F instead of E
- **WHEN** the card opens from the title
- **THEN** its interact row shows "F"

#### Scenario: Quick chat on the title
- **GIVEN** the title screen
- **WHEN** the card opens
- **THEN** the quick chat row reads "Chat rápido (en grupo)" with "Q" and "RB"

#### Scenario: The map row
- **GIVEN** a solo run, offline, with exactly 1 player and the run menu open
- **WHEN** the player picks "Controles"
- **THEN** the card shows "Mapa" with "M" and no gamepad button, under "Menú"

## ADDED Requirements

### Requirement: The map page
The run menu's "Mapa" SHALL open a paper page inside the 640×360 view with the island this peer's player stands on, north up: seen cells in full ink, cells only the charts showed lighter, nothing where the map knows nothing; the landmarks it knows; this player in red and the other living players on the island in ink; a line with the island's name and how it was drawn, or "En el mar" at sea; a legend. Solo: one offline player sees the same page, the run frozen under it.

#### Scenario: A solo player opens the map
- **GIVEN** a solo run, offline, with exactly 1 player who has just landed on the reef
- **WHEN** the player opens the run menu and picks "Mapa"
- **THEN** a paper page shows the cells round the landing in ink and the rest blank, a red mark where the player stands, a line with the reef's name and "Lo que has visto", and the run stays frozen

### Requirement: The map page reads and changes nothing
The map page SHALL be read-only and local: it reads what this peer holds, sends nothing, changes nothing of the run, and follows the run while open (a co-op run goes on under the menu). Esc, the gamepad back button and "Volver" close it, returning to the menu with "Mapa" focused. Solo: the same with one offline player.

#### Scenario: Back to the menu
- **GIVEN** a solo run with the map open
- **WHEN** the player presses Esc
- **THEN** the page closes and the menu shows with "Mapa" focused

### Requirement: The map key
The map action (M) SHALL open the run menu straight on the map page, from play or from any view of the menu; with the map page open it SHALL close the menu and let the run go on. A gamepad opens the map from the menu's "Mapa". Solo: the same, freezing the run while the map shows.

#### Scenario: M opens and closes the map
- **GIVEN** a solo run, offline, with exactly 1 player and no menu open
- **WHEN** the player presses M, then M again
- **THEN** the first press shows the menu on the map page with the run frozen, and the second closes it and the run goes on

### Requirement: What the map remembers
Each peer SHALL keep its own map of the island its own player stands on, from the island every peer builds from its seed and that player's position: four times a second, the cells within 10 tiles of the player by day, 6 at dawn and dusk and 3 at night are marked seen, for the rest of the stay. A new island starts a blank map. Nothing is sent, nothing of the run changes, and each player's map is their own. Solo: the one player's map, offline.

#### Scenario: Walking fills it in
- **GIVEN** one offline player on a reef by day, with a blank map
- **WHEN** they walk 20 tiles along the beach
- **THEN** every cell within 10 tiles of the path is seen and a cell 15 tiles inland of the path is not

#### Scenario: The night shows less
- **GIVEN** one offline player standing still at night on a blank map
- **WHEN** the map looks
- **THEN** cells within 3 tiles are seen and a cell 4 tiles away is not

#### Scenario: A new island, a new map
- **GIVEN** a player whose map of island 2 is half seen
- **WHEN** the party lands on island 3
- **THEN** the map is of island 3 and only the cells round the landing are seen

#### Scenario: Each peer its own map
- **GIVEN** a host and a client on the same island, standing far apart
- **WHEN** both maps look
- **THEN** the host's map has the cells round the host and the client's map the cells round the client, and no message carried either

### Requirement: The charts chart the island
While this peer's player carries an item that reveals layouts (the charts), every cell of the island they stand on SHALL be known to their map as charted, drawn lighter than a seen cell, and the page's line says "Con las cartas: la isla entera". What was charted stays for the stay when the charts leave the bag. Solo: one offline player with the charts sees the whole island.

#### Scenario: The charts in the bag
- **GIVEN** one offline player who lands on a reef carrying the charts
- **WHEN** the map looks
- **THEN** every cell of the reef is known, the cells away from the player are charted, and the landmarks of the whole reef are on the page

### Requirement: What the map marks
The map SHALL show only the island's terrain and these landmarks, each where the map knows its cell: the raft's site, the bench, shelters and huts, fresh water to drink, tide pools, palms and signs. It never shows a pick-up (so no secret item and no unknown plant's place), a hiding spot, the start of a route or a creature. Solo: the same.

#### Scenario: Only what is known is marked
- **GIVEN** one offline player who has seen the reef's beach round the landing and not its far end
- **WHEN** the map lists its landmarks
- **THEN** the palms and the raft's site near the landing are listed, the palms of the far end are not, and no pick-up, hiding spot or route start is listed

### Requirement: Nothing secret on the map
On a secret island (the hidden cay) the charts SHALL chart nothing: its map fills in only where the player walks. The secret pieces (the broken compass, the map with no north) reveal no layout: carrying them charts nothing. Solo: the same.

#### Scenario: The hidden cay is never charted
- **GIVEN** one offline player carrying the charts on the hidden cay
- **WHEN** the map looks
- **THEN** only the cells round the player are known

#### Scenario: The secret map is no chart
- **GIVEN** one offline player carrying the map with no north and no charts
- **WHEN** the map looks on a reef
- **THEN** only the cells round the player are known
