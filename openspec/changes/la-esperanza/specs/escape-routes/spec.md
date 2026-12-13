# Spec Delta

## ADDED Requirements

### Requirement: Rolled routes on a drawn island
A drawn island MAY list rolled route rows (`IslandLayoutData.route_rows`, each a `ChainRouteEntryData`). Each row's carrier `chance` SHALL be rolled once for the run's own island, with dice seeded by the island's hash (el-nido's carrier roll), so every peer offers the same routes with nothing sent. Rolled routes are offered after the island's `route_ids`. The island as drawn (run seed 0) SHALL offer its `route_ids` alone. A row that is always offered, or whose chance is not between 0 and 1, is a content error.

#### Scenario: The sandbar as drawn
- **GIVEN** the sandbar as drawn, or a run with seed 0
- **WHEN** its routes are listed
- **THEN** they are the raft and binoculars-and-swim alone

#### Scenario: Every peer sees the same boat
- **GIVEN** a host and a client on the same run's sandbar, which rolled the boat
- **WHEN** the island is built on each
- **THEN** the boat stands at the same path and cell on both, carried by Ramón, and nothing was sent for it

### Requirement: Ramón's boat off the sandbar
The sandbar SHALL list one rolled row: `fishing_boat`, chance 0.3, carrier Ramón (`ramon`) (docs/ISLANDS.md: "signal the fishing boat (Ramón, 30%)"). When it rolls, the boat works as in "Signal a fishing boat", and the raft stays guaranteed. Solo alternative: none needed; one player lights the fire and hails alone.

#### Scenario: About three runs in ten
- **GIVEN** 400 different island hashes for the sandbar
- **WHEN** each island's routes are listed
- **THEN** between 80 and 160 of them offer the fishing boat after the raft and binoculars-and-swim, and each lists the same routes when asked again

#### Scenario: Solo rides Ramón's boat to the coast cay
- **GIVEN** exactly one offline player in a run whose sandbar rolled the boat, beside its lamp in its hour with a lit fire one tile away, in an hour the boat stops
- **WHEN** the player hails it and the crossing runs
- **THEN** the route starts for that player alone, they land on the coast cay, and no boat is beached there

### Requirement: The hailer hears the carrier go past
When a carrier that may not stop (see "Carriers that may not stop") goes past, the refusal the hailer hears (see "A refused route says why") SHALL name the island's carrier when the island's row names one: "Ramón siguió de largo. ¿No te vio, o no quiso?" A carrier with no name keeps the plain line ("El barco siguió de largo."). The host sends it only to the hailer's peer.

#### Scenario: Told it went past
- **GIVEN** exactly one offline player on a sandbar that rolled Ramón's boat, with a fire beside them in an hour the boat does not stop
- **WHEN** they hail it
- **THEN** nobody leaves and their notice row reads "Ramón siguió de largo. ¿No te vio, o no quiso?"

#### Scenario: Only the hailer hears it
- **GIVEN** a host and a client, and a boat that does not stop
- **WHEN** the client hails it
- **THEN** the client hears the refusal naming Ramón, and the host's own HUD hears nothing

### Requirement: Ramón remembers the trip
When a carrier that the island's row names (Ramón for the sandbar's boat) takes riders, the host SHALL set the run flag `rode_with_<npc id>` (`rode_with_ramon`). A carrier that goes past SHALL set nothing. On the first reef, Ramón's first talk to a player SHALL open with the trip when the flag is set, then ask about the blue raft as his plain greeting does, then offer his favour; without the flag his plain greeting plays. Solo alternative: none needed; the lone rider is remembered.

#### Scenario: Solo, remembered on the first reef
- **GIVEN** exactly one offline player who rode Ramón's boat off the sandbar
- **WHEN** they reach the first reef and talk to Ramón for the first time
- **THEN** he says "¡Mira quién llegó! Los del banco. ¿Viste que La Esperanza sí flota?…", then that half the traps are his, then asks about the blue raft and expects no answer, then offers his favour

#### Scenario: A boat that went past
- **GIVEN** exactly one offline player whose hail the boat went past
- **WHEN** the hail is answered
- **THEN** the run flag `rode_with_ramon` is not set

#### Scenario: A client is remembered by the host
- **GIVEN** a host and a client, and Ramón's boat that stops for the client
- **WHEN** the client boards
- **THEN** the host's run sets `rode_with_ramon`, and on the first reef the client who talks to Ramón hears the greeting that remembers the trip, chosen on the host and sent as line ids
