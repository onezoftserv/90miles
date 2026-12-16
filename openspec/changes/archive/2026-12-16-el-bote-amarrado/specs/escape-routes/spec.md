## ADDED Requirements

### Requirement: The family's boat
Route `bote_familia` SHALL be the fishing boat of Rosita's family on the storm key: a carrier on the shore water nearest the family's house, showing at any hour and found by a player within 12 tiles of it. Every standard storm key SHALL offer it beside the raft and the tarp sail, its row guaranteed and starting at the house the island already stands, so nothing more is placed and no draw moves; Papo's launch still comes at half. A chain variant whose family is not there (the half-built hotel) SHALL NOT offer it. With exactly 1 player nothing differs.

#### Scenario: Every family's storm key offers the boat by the house
- **GIVEN** island 5 of `storm_family`, its standard drawn, generated for a 1-player run for each of run seeds 1 to 100
- **WHEN** its routes are rolled
- **THEN** each offers the raft, the tarp sail and the family's boat, some also Papo's launch, the boat's start is the house's cell, and the island's rows, POIs and pick-ups are the ones generated with no boat row

#### Scenario: Solo finds the boat
- **GIVEN** exactly one offline player who has just landed on the storm key
- **WHEN** they walk within 12 tiles of the boat
- **THEN** the boat's route is discovered, and the boat floats on the water by the shore nearest the family's house

### Requirement: Tying the family's boat down
A carrier whose route is tied against the hurricane (`RouteData.storm_tie`: the family's boat) SHALL take its care only while the island's hurricane is warned and more than 2 s from coming in, the same window as the raft's tie. A player beside it holds "Amarrar el bote" for 8 s, with nothing in hand needed and nothing spent, and it is tied: ready to ride, and the run flag `bote_familia_amarrado` (the route's id and `_amarrado`) is set, whose line every peer reads ("Amarraron el bote de la familia. Cuando pase el ciclón, el marido de Rosita los saca de aquí."). Outside that window no tie is offered, and a hold that ends outside it on the host ties nothing. When the hurricane comes in, a carrier not tied SHALL be lost: gone for every peer, carrying nobody, and the run flag `bote_familia_perdido` is set, whose line every peer reads ("El ciclón se llevó el bote de la familia."); a tied one holds. The tie and the loss are the host's, and every client and a late joiner see them. With exactly 1 player, offline, the lone player ties it alone.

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

### Requirement: The family's boat's crossing
Once the hurricane has passed, the tied family's boat SHALL carry everyone within 6 tiles of it to the next island: a boat of 160 integrity, 60 to 75 s at sea before the ramp's scaling, with threats, sharks and squall damage at half and nobody thrown off. Rosita's husband takes it back home, so it is not beached on the next island, and the party's raft stays on the storm key; on the final bar the party finds the parts of a raft left by others, as any party that lands with no raft does. While the hurricane is warned or blowing its launch is refused as every route's is, and its prompt says why. With exactly 1 player, offline, the lone player rides it alone.

#### Scenario: Solo leaves on the family's boat
- **GIVEN** a 1-player run, offline, on the storm key with the boat tied, the hurricane passed and the next island the final bar
- **WHEN** the player starts the boat's route beside it
- **THEN** they cross on a boat of integrity 160 and land on the final bar, where no raft of theirs is beached and the raft site holds the leftover parts

#### Scenario: The boat waits out the storm
- **GIVEN** exactly one offline player beside the tied boat while the hurricane is warned
- **WHEN** they start its route
- **THEN** it is refused with the rough-sea line, the prompt shows that line, and nothing is spent
