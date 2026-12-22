## MODIFIED Requirements

### Requirement: The dominoes table on every peer
The table SHALL be host state carried by the rest's own messages (coop-networking "Rest on every peer"): a player's `DOMINO` state reaches every peer in the run with the other rest states, and a joiner or a player back in the run receives them once its island has loaded. A client's dealt use is a use request like any other: the host checks it and seats the table. Each peer draws a mark over every seated body; a seated player's own screen reads «Jugando dominó…», with «X de N jugando o durmiendo» in co-op (a party of more than one), and «Cualquier tecla pa' levantarte (se acaba la partida)», over the island, which is not darkened, and the table's short lines (why they sat, why the game ended) show with them. A press on a seated client asks the host to get it up, and the host ends the game for the whole table. The lines of the table reach only the player each is for; the crabs' line reaches every player on the island. A client applies only what the host sends. Solo has no client: nothing is sent.

#### Scenario: A client deals
- **GIVEN** a host and a client by a lit fire at night, 2 tiles apart, both standing still, the client holding the dominoes
- **WHEN** the client uses *Jugar*
- **THEN** both are at the table on both peers, both peers draw the mark over both bodies, the client's screen reads «Jugando dominó…» and the pace is 6

#### Scenario: A client gets up
- **GIVEN** a host and a client at the table
- **WHEN** the client presses a key
- **THEN** both are on their feet on both peers and both read «Alguien se paró de la mesa. Se acabó la partida.»

#### Scenario: A joiner sees the table
- **GIVEN** a host and a client at the table at night
- **WHEN** a second client joins and its island loads
- **THEN** the joiner has both at the table, draws the mark over both bodies, is on its own feet and reads «2 de 3 durmiendo»

#### Scenario: The feast on every screen
- **GIVEN** a host and a client at the table the whole night, a raw fish lying by the fire
- **WHEN** dawn begins
- **THEN** the fish is gone on both peers and both read the crabs' line
