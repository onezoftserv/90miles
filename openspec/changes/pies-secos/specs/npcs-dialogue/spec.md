## ADDED Requirements

### Requirement: Talk about a sign that was read
A POI MAY name NPCs who talk about its sign, in order. Once a player has read that sign on this island (island-generation "A POI's sign rewards its reading"), the host SHALL start one exchange as soon as that reader, alive, standing, able to speak, not held and on the island, is within 8 tiles of the first named NPC with a living body there, standing or in the party. The exchange plays the lines of that NPC's dialogue state `call_sign_<poi id>` in order, the NPC's over the NPC and the player's over the reader, once a run for each POI. It changes no meter, status, flag or item. At the piling (`el_pilote`) the order is El Viejo Tomás, then Ramón. With exactly 1 player, offline, the lone player is the reader and says the player's line.

#### Scenario: Solo with Ramón on the bar
- **GIVEN** one offline player on a final bar with the piling, Ramón standing there and no Tomás
- **WHEN** they read the board, close the note and come within 8 tiles of Ramón
- **THEN** Ramón says "Antes, con un pie ahí arriba ya eras americano.", the player "¿Y ahora?" and Ramón "Ahora eres un tipo parado en un pilote.", and reading the board again starts nothing

#### Scenario: Solo with Tomás asking to stay
- **GIVEN** one offline player on a final bar with the piling, Tomás asking to stay and Ramón standing there
- **WHEN** they read the board and come within 8 tiles of Tomás
- **THEN** Tomás speaks first and last with the player's answer between, Ramón says nothing about it, and Tomás still asks to stay

#### Scenario: Out of earshot it waits
- **GIVEN** a player who has read the board and stands more than 8 tiles from the speaker
- **WHEN** time passes
- **THEN** nobody speaks until they come within 8 tiles

#### Scenario: Nobody has read the board
- **GIVEN** a player beside Ramón on the bar with the board unread
- **WHEN** time passes
- **THEN** no exchange starts
