## MODIFIED Requirements

### Requirement: Marisol rides only what floats under her
A companion SHALL refuse a route whose vessel is not on its list, or a swimmers' route when it cannot swim; Marisol's list SHALL be the raft, the boat and the car. When a launch leaves a companion that stands within the boarding radius because it refuses that vessel, every peer SHALL see it call out its `refuse_vessel` line, or the one it has for that route (`refuse_<route id>`), and the launch prompt SHALL name it as staying.

#### Scenario: The dolphins
- **GIVEN** one offline player with Marisol beside them
- **WHEN** they launch on the dolphins
- **THEN** she calls out that seven months along she does not swim, and she stays

### Requirement: The smugglers' robbery
On the robbery they SHALL call it and mark every player they saw for the file's robbery time. When a mark runs out and that player is still within the file's run reach, the host SHALL take every unit the player carries except keepsakes and secret things. A player beyond the run reach before then keeps everything and the mark ends. Once no mark is left they shove off. They SHALL say that they robbed somebody, and the run SHALL remember it, only when they took something; from a player with nothing on them but keepsakes they leave with a line of their own that says there was nothing (`call_robbed_empty`). Nobody is hurt; talking to them does not stop it.

#### Scenario: Solo is robbed
- **GIVEN** one offline player 3 tiles from them carrying 3 coconuts, 2 ropes and a keepsake, on a robbery night
- **WHEN** the robbery time passes with the player still there
- **THEN** 5 units are gone, the keepsake stays, the player is alive and the smugglers leave

#### Scenario: Solo runs and keeps it all
- **GIVEN** the same player, marked
- **WHEN** they get beyond 8 tiles before the robbery falls
- **THEN** they keep everything, nothing is robbed and the smugglers leave

#### Scenario: Solo with nothing to take
- **GIVEN** one offline player, marked, carrying a keepsake and nothing else
- **WHEN** the robbery time passes with the player still there
- **THEN** the smugglers say that there was nothing and leave, and nobody speaks of a robbery later in the run

### Requirement: Talk about a sign that was read
A POI MAY name NPCs who talk about its sign, in order. Once a player has read that sign on this island (island-generation "A POI's sign rewards its reading"), the host SHALL start one exchange as soon as that reader, alive, standing, able to speak, not held and on the island, is within 8 tiles of the first named NPC with a living body there, standing or in the party. The exchange plays the lines of that NPC's dialogue state `call_sign_<poi id>` in order, the NPC's over the NPC and the player's over the reader, once a run for each POI. It changes no meter, status, flag or item, and Tomás's last line holds whether he still asks to stay or has already been talked round. At the piling (`el_pilote`) the order is El Viejo Tomás, then Ramón. With exactly 1 player, offline, the lone player is the reader and says the player's line.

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

## ADDED Requirements

### Requirement: Under his eye Ramón knows who he is talking to
While inspector Garrido watches Ramón, what Ramón says in a low voice SHALL fit whoever hears it as his own words do: whoever already holds his four traps is asked to hand them over, not to go and haul them; and whoever knows him from an earlier run is reminded of how the catch is cured, not taught it, under a red tide too. The same with exactly 1 player, offline.

#### Scenario: Solo, an old acquaintance
- **GIVEN** one offline player who met Ramón in an earlier run, on his reef with Garrido there and not bribed
- **WHEN** they hand Ramón the wood
- **THEN** he tells them, in a low voice, not to forget how the catch is cured

#### Scenario: A friend with the traps in the bag
- **GIVEN** a host and a client on Ramón's reef with Garrido there and not bribed, the favour asked of the host
- **WHEN** the client, who has not talked to Ramón yet, holds his four traps and talks to him
- **THEN** he asks for the traps in a low voice, and does not send the client to the shallows

### Requirement: The señora offers no trade with nothing left to tell
Whoever greets the señora of the cay for the first time once the party has told her the three stories SHALL hear that the water is gone and that the shade is free, and no offer of water for a story, whether she knows them from an earlier run or not. With exactly 1 player, offline, this is never met: the greeting comes before the stories.

#### Scenario: The friend who comes late
- **GIVEN** a host who has told her the three stories and a client who has not talked to her
- **WHEN** the client talks to her
- **THEN** she says that the others already told her the three, and offers nothing
