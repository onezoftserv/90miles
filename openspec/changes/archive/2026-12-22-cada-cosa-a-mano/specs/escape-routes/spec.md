## MODIFIED Requirements

### Requirement: Sightings
A route whose starter kind is SIGHTING SHALL be started from a carrier seen just off the beach. Every peer SHALL place one per offered SIGHTING route, at the same path, on the water cell (deep or shallows) with a land cell beside it that is nearest the raft site (the solo spawn without one), each at least 4 cells from the ones before. A carrier with no starter POI SHALL keep at least 3 tiles, in a straight line, from the ground the raft is drawn over, so that no spot is within reach of both; where no such water exists it SHALL take the nearest as if the raft were not there. It SHALL show and be usable only while every clock or weather requirement of the route holds on the shared clock; using it SHALL ask the host to start the route, and the host SHALL check every requirement as for any route. Riders SHALL gather within the route's boarding radius of the carrier. A SIGHTING route SHALL be discovered only by a player within its reveal radius of the carrier while it shows; the host SHALL check discovery at least once a second. Solo alternative: none needed; one player sees, finds and uses it alone.

#### Scenario: The carrier waits by the beach
- **GIVEN** an island offering a SIGHTING route
- **WHEN** it is furnished on the host and on a client
- **THEN** both have the carrier at the same path and cell, on water beside land

#### Scenario: Seen only when near
- **GIVEN** exactly one offline player 40 tiles from the dolphin pod at dawn in calm weather
- **WHEN** discovery is checked, and again with the player beside the pod by day, and again beside it at the next dawn
- **THEN** the dolphins are discovered only the third time

#### Scenario: Solo hails the boat, not the raft
- **GIVEN** one offline player on any island that offers the fishing boat, at noon with a mirror, on the beach beside the boat
- **WHEN** they press interact
- **THEN** the boat is hailed and the raft's site is not worked

### Requirement: A route granted by an effect
The effect `GRANT_ROUTE` SHALL make the island the party is on offer its route from then on, already discovered. Paid by an NPC's favour, the NPC SHALL carry it by name (the rules of a named carrier: one boatload, and he sails with it), and a SIGHTING route's carrier SHALL appear on the free shore water cell nearest the NPC's cell, clear of the island's other carriers and of the raft as every carrier with no starter POI ("Sightings"); applied by anything else, it appears nearest the actor by the same rule and nobody carries it by name. A carrier under guard (the guard's dinghy) lies where its guard left it, whatever is near. The host SHALL tell every peer, with the carrier's cell, so every peer has the same carrier at the same place, and SHALL tell every player who joins later before it tells them who left by which route. The grant SHALL do nothing for an unknown route, a route the island already offers, a route the journey's last island does not offer there, or a SIGHTING route with no shore water for its carrier. An island that loads anew SHALL be granted again a route an NPC's favour granted on it, where that NPC stands again. A client SHALL ignore a grant that does not come from the host. Solo: the one player's favour grants the route and they may ride it alone.

#### Scenario: Solo, the boat comes for the traps
- **GIVEN** one offline player on the first reef who hands Ramón his four traps
- **WHEN** the favour is paid
- **THEN** the island offers `esperanza_nasas`, discovered, carried by Ramón, and its boat floats on the shore water cell nearest Ramón

#### Scenario: Solo, the ride
- **GIVEN** that player standing within 6 tiles of the boat, out of a patrol's sight
- **WHEN** they board it
- **THEN** they leave the island on La Esperanza II with no price paid, Ramón's standing figure is gone, the boat is gone, and the flag `rode_with_ramon` is set

#### Scenario: She holds four and he counts himself
- **GIVEN** four players by the boat
- **WHEN** one of them boards
- **THEN** that player and the two nearest the boat leave, and the fourth stays

#### Scenario: A client has the boat
- **GIVEN** a host and a client (with 1 player the host's own routes are the whole case)
- **WHEN** the host grants `esperanza_nasas` near Ramón
- **THEN** the client offers it too, with its carrier at the same position, and can board it

#### Scenario: A joiner has the boat
- **GIVEN** a host that granted `esperanza_nasas`
- **WHEN** a player joins
- **THEN** the joiner offers it, with its carrier at the same position

#### Scenario: Nothing twice
- **GIVEN** an island that already offers `esperanza_nasas`
- **WHEN** it is granted again
- **THEN** nothing changes and no client is told

#### Scenario: Only the host grants
- **GIVEN** a client
- **WHEN** a grant reaches it from anyone but the host
- **THEN** the client's routes do not change

#### Scenario: La Esperanza II, por las nasas
- **GIVEN** the route `esperanza_nasas`
- **WHEN** it is read
- **THEN** it is a SIGHTING route drawn as La Esperanza II, with no requirement, FIXED capacity 3, seen at launch, and its own prompt words and arrival lines
