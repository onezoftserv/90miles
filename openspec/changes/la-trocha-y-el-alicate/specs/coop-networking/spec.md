## ADDED Requirements

### Requirement: The trail on every peer
The machete's trail SHALL be kept on every peer by a keeper at the same path in the session, furnished with the island where its ground has mangrove. The host decides every cut and sends each physics frame's new cells to every client with a player in the run in one reliable message. A player who joins or comes back during a stay SHALL be sent the whole trail after the join state. Each peer reads its own copy for its players' steps, so a client predicts its own walk on the trail and, with a cutting tool in hand, on uncut roots. Solo: nothing is sent.

#### Scenario: A client hears the host's trail
- **GIVEN** a host and a client on the mangrove key
- **WHEN** the host's player cuts three cells with the machete in hand
- **THEN** the client's copy has the three cells cut, and the client's player wades them at the trail's share while the roots beside stay at half

#### Scenario: A joiner finds the whole trail
- **GIVEN** a trail cut on the host
- **WHEN** a third player joins the run on the key
- **THEN** their copy holds every cell of the host's trail

### Requirement: The freighter's nails on every peer
The freighter's plates SHALL stand on every peer at the same path in the session (`Pry_<poi id>`). A client's pull is its own body's interaction, held on the host with the tool in that body's hand; the host gives the nails into the client's bag there, which reaches the client as its inventory does, and sends every client with a player the count left. A player who joins or comes back during a stay SHALL be sent the count left after the join state. Solo: nothing is sent.

#### Scenario: A client pries
- **GIVEN** a host and a client on the shipwreck reef, the client's player with pliers in hand
- **WHEN** the client's pull completes on the host
- **THEN** the client's bag holds two nails and the client's copy of the plates has six left

#### Scenario: A joiner finds what is left
- **GIVEN** plates with six nails left on the host
- **WHEN** a third player joins the run on the reef
- **THEN** their copy has six left
