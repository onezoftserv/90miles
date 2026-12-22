## MODIFIED Requirements

### Requirement: Tying the family's boat down
A carrier whose route is tied against the hurricane (`RouteData.storm_tie`: the family's boat) SHALL take its care only while the island's hurricane is warned and more than 2 s from coming in, the same window as the raft's tie. A player beside it holds "Amarrar el bote" for 8 s, with nothing in hand needed and nothing spent, and it is tied: ready to ride, and the run flag `bote_familia_amarrado` (the route's id and `_amarrado`) is set, whose line every peer reads ("El bote de la familia 'tá amarrao. Cuando pase el ciclón, el marido de Rosita te saca de aquí."). Outside that window no tie is offered, and a hold that ends outside it on the host ties nothing. When the hurricane comes in, a carrier not tied SHALL be lost: gone for every peer, carrying nobody, and the run flag `bote_familia_perdido` is set, whose line every peer reads ("El ciclón se llevó el bote de la familia."); a tied one holds. The tie and the loss are the host's, and every client and a late joiner see them. With exactly 1 player, offline, the lone player ties it alone.

#### Scenario: Solo ties the boat down
- **GIVEN** exactly one offline player beside the family's boat, 30 s after landing on the storm key, with an empty bag
- **WHEN** they hold "Amarrar el bote" for 8 s
- **THEN** the boat is tied, their bag is as it was, `bote_familia_amarrado` is set and its line shows; when the hurricane comes in the boat is still there, and after it passes it takes riders

#### Scenario: An untied boat is lost
- **GIVEN** exactly one offline player on the storm key who never tied the boat
- **WHEN** the hurricane comes in
- **THEN** the boat is gone, `bote_familia_perdido` is set and its line shows, and after the storm its route carries nobody

#### Scenario: No tie once the storm is on it
- **GIVEN** the boat untied on a storm key whose hurricane comes in within 2 s
- **WHEN** a player holds at it
- **THEN** no tie is offered and nothing changes; after the hurricane has passed no tie is offered either

#### Scenario: A client ties the boat
- **GIVEN** a host and a client on the storm key, the hurricane warned
- **WHEN** the client's player holds "Amarrar el bote" for 8 s at the boat
- **THEN** the boat is tied on the host and the client, both read the flag's line, and a client that joins later sees it tied
