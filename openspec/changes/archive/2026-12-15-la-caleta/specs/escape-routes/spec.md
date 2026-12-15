# Spec Delta

## ADDED Requirements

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
- **WHEN** that player boards
- **THEN** the riders are that player and the two others nearest the boat, and the fourth stays on the island

### Requirement: La Esperanza II sails at night
The cove's launch SHALL be seen as the raft's: a launch a patrol sees does not start and spends nothing, so in practice the boat sails at night out of the searchlight. Ramón SHALL say so in his greeting at the boat, and by day his ready line SHALL tell a player who holds the nails to wait for the dark.

#### Scenario: By day nothing sails
- **GIVEN** exactly one offline player beside the boat by day, carrying three nails
- **WHEN** they talk to Ramón
- **THEN** he tells them to wait for the dark, and a launch from there would be seen by the patrol

### Requirement: A named skipper's boat takes one boatload
A route carried by a named NPC (its row's carrier) SHALL carry one boatload per island: once it sails, its carrier SHALL be gone from the island on every peer, a joiner included, and SHALL start nothing more. This holds for Ramón's boat off the sandbar too.

#### Scenario: The one left behind cannot follow
- **GIVEN** a coast cay whose boat sailed with three riders
- **WHEN** the player who stayed tries to board it
- **THEN** the boat is not there and nothing starts

#### Scenario: A joiner after the sailing
- **GIVEN** a host whose cove boat already sailed
- **WHEN** a client joins on the coast cay
- **THEN** the client sees no boat and no Ramón in the cove

### Requirement: A carrier's prompt warns of a seen launch
A carrier ready to ride whose route is seen at launch SHALL add the raft's launch warning lines to its prompt while a patrol would see the launch from where the player stands: by day "De día te ve la lancha." and "Sal de noche o con turbonada.", at night "La luz te 'tá alumbrando.". The warning never refuses. Solo the same.

#### Scenario: By day at Ramón's boat
- **GIVEN** exactly one offline player beside La Esperanza II by day, carrying three nails
- **WHEN** the HUD is drawn
- **THEN** the prompt's lines include "De día te ve la lancha." and "Sal de noche o con turbonada."

#### Scenario: At night out of the light
- **GIVEN** the same player at night, no searchlight on them
- **WHEN** the HUD is drawn
- **THEN** no warning line shows
