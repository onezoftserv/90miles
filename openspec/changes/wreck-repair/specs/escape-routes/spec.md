# Spec Delta

## ADDED Requirements

### Requirement: Care steps
A tended carrier SHALL take, after its feeding, each of its care steps in order: `count` units, each any one of the step's items from the user's own inventory, one a use, with the step's own prompt. Only a player carrying one of the step's items SHALL be offered it. The units given SHALL be the host's and reach every client and joiner as the turtle's care does. Solo alternative: none needed; one player gives every unit.

#### Scenario: The step's prompt on a joiner
- **GIVEN** a host that bailed the wreck and gave it four nails and one resin
- **WHEN** a client joins
- **THEN** the client's wreck shows the caulking prompt

### Requirement: Route finds
An island that offers a route with `island_finds` SHALL lay those items as host pick-ups, one stack per item, on land a player can walk to from the landing, at least 10 steps from it and 8 apart, never scaled by party size. Solo alternative: none needed.

#### Scenario: The wreck's parts are on the island
- **GIVEN** an island offering the wreck
- **WHEN** its pick-ups are laid
- **THEN** 4 nails, 2 resin and a fuel drum lie on walkable land

### Requirement: Repair the wreck
The `wreck_repair` route SHALL be a SIGHTING route (`game/resources/routes/wreck_repair.tres`) whose launch lies in the water by the beach at any hour, found within 12 tiles. It is bailed in a 10 s hold, then takes 4 nails, 2 resin and an oar or a fuel drum; then it takes everyone within 6 tiles. Its crossing is the boat (integrity 200, not beached), 60–75 s, threats, sharks and squall damage ×0.5, nobody dumped. Once it leaves it is gone for every peer. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one rider is everyone.

#### Scenario: Solo repairs and sails the wreck
- **GIVEN** exactly one offline player on an island offering the wreck, whose next island is the coast cay
- **WHEN** the player picks up the laid parts, bails the launch, gives it the nails, the resin and the drum, and sails it
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: Leaking, it carries nobody
- **GIVEN** a bailed launch with four nails and no resin
- **WHEN** a player asks to start the route
- **THEN** it is refused
