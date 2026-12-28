## MODIFIED Requirements

### Requirement: Follow the dolphins
The `dolphins` route SHALL be a SIGHTING route (`game/resources/routes/dolphins.tres`) that needs dawn and clear weather, takes each swimmer within 6 tiles of the pod with at least 75 energy, and crosses swimming (vessel DOLPHIN_POD) with a 0.2 swim drain factor and no shark, neither one of the crossing's plan nor one that rides along ("Crossing creature roll"). It is found within 12 tiles of the pod. Missing dawn means waiting for the next one. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one swimmer at 75 energy is a full party.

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

#### Scenario: Solo, no hammerhead rides along
- **GIVEN** exactly one offline player who leaves the fifth island with the pod, and a hammerhead whose crossing rule always comes up
- **WHEN** the crossing launches
- **THEN** no hammerhead is placed; beside a raft on the same sea one is
