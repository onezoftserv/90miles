## ADDED Requirements

### Requirement: The later prints on every peer
Each peer SHALL work out for itself, from the run's number and the heading the party took, what it draws and says of the later prints: that this crossing slides, is in the closer fog or has rain at the end, how far one sees in it and when a rock is called; and which island of the run has the plane, the fire or the dinghy that was sold. Clients keep taking the plan, the sky, the vessel's place and the run's marks from the host, as always, and the side to which the sea slides and how many launched go with the plan, so that somebody who joins a lone rider in the fog has the lone rider's round. The push, the breakers' toll, the fog, the squall and who gets how many cups SHALL be the host's alone, and a client's word about any of it changes nothing. A peer that joins while a crossing by one of these is under way, or on the island one of them speaks of, SHALL have all of it from what a joiner is sent. No new message is sent. With exactly 1 player offline nothing is sent.

#### Scenario: A client is carried to the side
- **GIVEN** a host and a client on a raft crossing by `corriente`, with nobody paddling
- **WHEN** 8 s go by on a line with 120 ms of delay
- **THEN** both screens show the raft on the same side within half a tile, the breakers on that side, and the same call

#### Scenario: Somebody joins in the fog
- **GIVEN** a party of two half way through a crossing by `neblina`
- **WHEN** a third player joins
- **THEN** they see 4 tiles round the one they watch, as the riders do

#### Scenario: Two crossings, two sizes
- **GIVEN** a party of three whose heading has `turbonada`, two of whom launch the raft and one a boat a minute later
- **WHEN** both have had their squall
- **THEN** the two have two cups each, and the one alone has three

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player who crosses by each of the five
- **WHEN** they have landed
- **THEN** everything applied and nothing was sent to anyone
