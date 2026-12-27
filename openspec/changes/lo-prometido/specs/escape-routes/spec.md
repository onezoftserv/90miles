## MODIFIED Requirements

### Requirement: Riders by capacity
The host SHALL pick riders among living, standing players on the island within the boarding radius (5 tiles, provisional) of the starter: `ALL` takes all of them, `PER_SWIMMER` those who pass every rider requirement, `FIXED` the sender and then the nearest. The sender must ride or nothing starts. Players not picked stay, keep every route the island offers and get a fresh raft site if a raft left. With exactly 1 player, the rider is that player.

#### Scenario: One stays behind
- GIVEN a 2-player run in calm weather, both carrying binoculars and beside each other, one at energy 100 and one at energy 99
- WHEN the first uses the binoculars twice within 6 s
- THEN only the first leaves; the second stays on the island, can still build and launch the raft, and can swim once at energy 100

### Requirement: Route items spent at the start
A route requirement that asks for an item and is marked to be used up SHALL take that many of the item from the player who starts the route. A rider requirement so marked SHALL take it from each rider. Both happen only once the route starts, after every check has passed. A refused start spends nothing. With exactly 1 player, that player is both the starter and the only rider.

#### Scenario: Solo board refused in calm, then started
- **GIVEN** a 1-player run, a player carrying one rigged board, on an island offering a route that needs trade wind and uses up one rigged board per rider
- **WHEN** the player asks to start it in calm weather, and then again once the weather is trade wind
- **THEN** the first request starts nothing and the board stays in the inventory; the second starts the route for that player and the board is gone

#### Scenario: Each rider spends their own
- **GIVEN** a party of 3 in trade wind beside each other, two of them carrying one rigged board each, on that route
- **WHEN** one of the two asks to start it twice within 6 s
- **THEN** the two board carriers ride and each has spent their own board; the third stays on the island with nothing spent, and the first ask spent nothing

#### Scenario: The starter's fuel jug
- **GIVEN** a 1-player run, a player carrying 2 fuel jugs, on a route that uses up 1 fuel jug from the starter
- **WHEN** the route starts
- **THEN** the player holds 1 fuel jug

### Requirement: Follow the dolphins
The `dolphins` route SHALL be a SIGHTING route (`game/resources/routes/dolphins.tres`) that needs dawn and clear weather, takes each swimmer within 6 tiles of the pod with at least 75 energy, and crosses swimming (vessel DOLPHIN_POD) with a 0.2 swim drain factor and no shark. It is found within 12 tiles of the pod. Missing dawn means waiting for the next one. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one swimmer at 75 energy is a full party.

#### Scenario: Solo follows the pod to the next island
- **GIVEN** exactly one offline player at 90 energy beside the pod at dawn in calm weather, on an island whose next island is the coast cay
- **WHEN** the player uses the pod and the 60 s crossing runs
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: A tired swimmer stays
- **GIVEN** exactly one offline player at 70 energy beside the pod at dawn
- **WHEN** the player uses the pod
- **THEN** the route does not start; at 80 energy it does

#### Scenario: Missing the dawn
- **GIVEN** a discovered pod and a rested player beside it
- **WHEN** they ask to start the route by day
- **THEN** it is refused, and it starts at the next dawn

#### Scenario: No shark with the pod
- **GIVEN** the `dolphins` route
- **WHEN** its crossing plan is rolled for any seed
- **THEN** the plan holds no shark pass

#### Scenario: Co-op, only the rested go
- **GIVEN** a host at 60 energy and a client at 100 beside the pod at dawn
- **WHEN** the client asks to start the dolphins twice within 6 s
- **THEN** only the client leaves and the host keeps the island and its routes

### Requirement: Ride the turtle
The `turtle` route SHALL be a SIGHTING route (`game/resources/routes/turtle.tres`) with carrier Vieja, tangled in a net on the water beside the beach, there at any hour, found within 10 tiles. She is freed in 8 s by hand or 3 s with a blade in hand (the blade wears), and fed three raw fish. She SHALL take two riders: the sender and the nearest other player within 3 tiles. The crossing's vessel is the turtle (integrity 80, not beached on arrival), and a shark attack or a squall SHALL throw every rider who is not holding on (tied down) into the water. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one rider fills a two-seat carrier.

#### Scenario: Solo rides Vieja to the next island
- **GIVEN** exactly one offline player beside Vieja on an island whose next island is the coast cay, with three raw fish
- **WHEN** the player frees her, feeds her the three fish, rides her and the crossing runs
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: A knife cuts the net
- **GIVEN** exactly one offline player beside a tangled Vieja
- **WHEN** they hold interact bare-handed, and again with a knife in hand
- **THEN** the hold is 8 s bare-handed and 3 s with the knife

#### Scenario: She dives in a squall
- **GIVEN** one rider on the turtle, not tied down
- **WHEN** a squall or a shark attack lands
- **THEN** the rider is in the water; a rider tied down stays on

#### Scenario: Two seats for three
- **GIVEN** three players beside a freed and fed Vieja
- **WHEN** a client asks to start the turtle twice within 6 s
- **THEN** the client and the nearest other player leave, the third stays with the raft still on offer, and Vieja is gone for every peer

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
- **WHEN** one of them boards, and again within 6 s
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

### Requirement: The board on the reef
The board (`routes/tabla.tres`) SHALL be an item-use route of `tabla_vela`: it needs the trade wind; each rider SHALL carry a `tabla_vela` of their own, which the start spends, and not be bleeding; a nearby player without one stays. Vessel BOARD, 60 per board, lost on arrival, riders landing 10–20 tiles apart; 30–40 s; sharks ×1.3; the trade wind's current ×1.5; a squall or a shark throws the rider off. It is found by holding a board. The reef chain SHALL roll it (weight 0.4, never guaranteed) with the rental shack `caseta_alquiler` as its starter: a workbench with shade, 1–2 boards, a tarp, hardwood and 2 rope. `tabla_vela` is crafted at a workbench from a board, a tarp, hardwood and 2 rope in 60 s. One player can finish it alone.

#### Scenario: Solo rigs and sails
- **GIVEN** a solo run on a reef that rolled the board
- **WHEN** the player picks up the shack's pieces, rigs the board at its bench for 60 s and uses it in the trade wind
- **THEN** the route starts for that player alone, the board is spent, and they land on the next island without it

#### Scenario: Calm or bleeding
- **GIVEN** a player holding a rigged board
- **WHEN** they use it in calm weather, or while bleeding in the trade wind
- **THEN** nothing starts and nothing is spent

#### Scenario: One board, two players
- **GIVEN** a host with a rigged board and a client beside them with none, in the trade wind
- **WHEN** the host uses the board twice within 6 s
- **THEN** only the host leaves, on both peers, and the client stays ashore

### Requirement: Ramón's cove on the coast cay
The coast cay SHALL list one rolled row: `esperanza_ii`, chance 0.4, carrier Ramón (docs/ISLANDS.md, "Ramón's cove"). When it rolls, *La Esperanza II* SHALL lie moored in the bay with Ramón beside her. The route SHALL ask three nails, taken from the player who boards ("El trato"), and SHALL take three riders: that player and the two nearest the boat, since the boat holds four and Ramón counts himself. The raft stays guaranteed. Solo alternative: none needed; one player pays and rides alone.

#### Scenario: Four runs in ten
- **GIVEN** 400 different island hashes for the coast cay
- **WHEN** each island's routes are listed
- **THEN** between 120 and 200 of them offer *La Esperanza II* after the raft, and the coast cay as drawn offers the raft alone

#### Scenario: Solo pays and rides
- **GIVEN** exactly one offline player on a coast cay that rolled the cove, carrying three nails, beside the boat at night out of any searchlight
- **WHEN** they board it and the crossing runs
- **THEN** the three nails are gone, the route starts for that player alone, Ramón leaves the cove with the boat, and they land on the first reef, where Ramón greets them by the trip

#### Scenario: No nails, no ride
- **GIVEN** exactly one offline player beside the boat with two nails
- **WHEN** they board it
- **THEN** nothing starts and they keep their two nails

#### Scenario: Four players, three seats
- **GIVEN** four players within the boarding radius, one of them carrying three nails
- **WHEN** that player boards, and again within 6 s
- **THEN** the riders are that player and the two others nearest the boat, and the fourth stays on the island

### Requirement: A launch that leaves a friend ashore
When a launch would leave on the island a friend who could still come (living, free, connected and not among its riders; one on the ground counts), the launch prompt SHALL name them before the companions who would stay ("Papo se queda", "Papo y chela se quedan"; three or more are counted together, "Se quedan 3 en tierra"). The first press SHALL be only a warning: the host starts nothing, spends nothing and hails no carrier, whoever pressed reads who stays ("¿Y Papo? Se queda en tierra. Si es de verdad, dale otra vez.", or how many), and each friend who would stay reads who is about to go, for 6 s ("Yuni se va ya. ¡Pega un grito, que te deja!"). A second press of the same player within 6 s SHALL start it, unless it would leave a friend the first did not name: then it warns again, as a first press does. With the libreta, the map or another page of the menu open, a friend hears only the refusal's sound; the note of who left waits until they close it. The patrol's own warning comes first. The last tide, which takes everybody on their feet and free, asks nothing. Solo: there is no friend to leave, and the first press goes.

#### Scenario: One of three is still ashore
- **GIVEN** Yuni and chela beside a built raft and Papo 20 tiles away, with no patrol to see them
- **WHEN** Yuni holds the launch
- **THEN** the raft stays, Yuni reads that Papo stays, Papo reads that Yuni is about to go, and chela reads nothing

#### Scenario: They mean it
- **WHEN** Yuni holds the launch again within 6 s
- **THEN** the raft leaves with Yuni and chela

#### Scenario: Solo goes at once
- **GIVEN** exactly one player, offline, beside a built raft that nobody watches
- **WHEN** they hold the launch
- **THEN** the raft leaves at the first press

#### Scenario: Somebody else walks off
- **GIVEN** Yuni, warned a moment ago that Papo would stay
- **WHEN** Papo comes to the raft, chela walks away, and Yuni holds the launch again within 6 s
- **THEN** the raft stays, Yuni reads that chela stays, chela reads that Yuni is about to go, and the next press goes

#### Scenario: Left behind while reading
- **GIVEN** Papo with the libreta open as the raft leaves without him
- **WHEN** he closes it a minute later
- **THEN** he reads who took the raft
