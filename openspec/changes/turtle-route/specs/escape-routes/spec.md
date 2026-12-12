# Spec Delta

## ADDED Requirements

### Requirement: Tended carriers
A SIGHTING route whose carrier needs care (`RouteData.free_hold_s` above 0, or a `feed_item_id` with a `feed_count`) SHALL carry nobody until it is freed and fed. Using the carrier SHALL first free it after holding interact for `free_hold_s` (a tool in hand whose verb fits `free_tool_kind` shortens the hold), then take one `feed_item_id` from the user's own inventory per use until `feed_count` are fed, and only then ask the host to start the route. Only a player carrying the item SHALL be offered the feeding. The care SHALL be the host's, and every client, a joiner included, SHALL hear it through the island's routes node. When the route starts, the carrier SHALL be gone for every peer. A SIGHTING route with no discover conditions SHALL be discovered by a player within its reveal radius of the carrier. Solo alternative: none needed; one player frees, feeds and rides alone.

#### Scenario: Hungry, she carries nobody
- **GIVEN** exactly one offline player beside a freed Vieja who has eaten two fish
- **WHEN** the player asks to start the turtle route
- **THEN** it is refused, and it starts after the third fish

#### Scenario: The care reaches a joiner
- **GIVEN** a host that freed Vieja and fed her two fish
- **WHEN** a client joins
- **THEN** the client's Vieja is freed with two fish fed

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
- **WHEN** a client asks to start the turtle
- **THEN** the client and the nearest other player leave, the third stays with the raft still on offer, and Vieja is gone for every peer
