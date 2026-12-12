# Spec Delta

## ADDED Requirements

### Requirement: Sightings
A route whose starter kind is SIGHTING SHALL be started from a carrier seen just off the beach. Every peer SHALL place one per offered SIGHTING route, at the same path, on the water cell (deep or shallows) with a land cell beside it that is nearest the raft site (the solo spawn without one), each at least 4 cells from the ones before. It SHALL show and be usable only while every clock or weather requirement of the route holds on the shared clock; using it SHALL ask the host to start the route, and the host SHALL check every requirement as for any route. Riders SHALL gather within the route's boarding radius of the carrier. A SIGHTING route SHALL be discovered only by a player within its reveal radius of the carrier while it shows; the host SHALL check discovery at least once a second. Solo alternative: none needed; one player sees, finds and uses it alone.

#### Scenario: The carrier waits by the beach
- **GIVEN** an island offering a SIGHTING route
- **WHEN** it is furnished on the host and on a client
- **THEN** both have the carrier at the same path and cell, on water beside land

#### Scenario: Seen only when near
- **GIVEN** exactly one offline player 40 tiles from the dolphin pod at dawn in calm weather
- **WHEN** discovery is checked, and again with the player beside the pod by day, and again beside it at the next dawn
- **THEN** the dolphins are discovered only the third time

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
- **WHEN** the client asks to start the dolphins
- **THEN** only the client leaves and the host keeps the island and its routes

### Requirement: Clock conditions
`DAY_PHASE_IS` SHALL hold while the player's clock is in the condition's phase, and `TIME_IN_PHASE` while it is in that phase between `window_s.x` and `window_s.y` seconds into it (a negative bound counts back from the phase's end).

#### Scenario: The boat's first hour
- **GIVEN** a TIME_IN_PHASE condition for the night with window (0, 30)
- **WHEN** the clock reads 20:15, then 23:00
- **THEN** it holds the first time and not the second
