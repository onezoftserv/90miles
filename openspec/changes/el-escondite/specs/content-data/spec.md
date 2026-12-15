## ADDED Requirements

### Requirement: The chain family condition
A condition of kind `CHAIN_FAMILY_IS` SHALL hold when the island the actor is on belongs to the condition's chain family. A generated island has its chain's family; a drawn island has the family it was drawn as (the first sandbar a sandbar, the coast cay a coast cay). With no island known (no session, or no island keeper) it SHALL not hold, and `negate` inverts it as for any condition. Solo: it reads the same with one player.

#### Scenario: Solo on the mangrove key
- **GIVEN** one offline player on the mangrove key
- **WHEN** `CHAIN_FAMILY_IS` mangrove is checked for them
- **THEN** it holds, and `CHAIN_FAMILY_IS` coast does not

#### Scenario: Solo on the coast cay
- **GIVEN** one offline player on the coast cay
- **WHEN** `CHAIN_FAMILY_IS` coast is checked
- **THEN** it holds, and with `negate` it does not

#### Scenario: No island
- **GIVEN** a player outside any session
- **WHEN** `CHAIN_FAMILY_IS` is checked for any family
- **THEN** it does not hold

### Requirement: A POI placed last
A POI MAY be marked to be placed last (`placed_last`). On a generated island such a POI SHALL be placed after every other POI and the starters, with the POI dice where the other POIs left them, by the usual POI rules and at least its own minimum distance from every POI and starter. It counts toward the chain's POI count, and a required one that fits nowhere fails the attempt. A starter ignores the mark. Solo alternative: none needed; generation does not read the party.

#### Scenario: A POI placed last moves nothing
- **GIVEN** a chain that gains a guaranteed POI marked to be placed last (the mangrove key's hideout)
- **WHEN** islands are generated for the same run seeds with and without it, and both are accepted on the same attempt
- **THEN** every other POI, starter, pick-up and route is the same, and only the new POI and its own rows are added

#### Scenario: It waits for the starters
- **GIVEN** a painted island whose chain holds only a POI placed last and offers a route with a starter POI
- **WHEN** the island's POIs and then its starters are placed
- **THEN** the POI placed last draws nothing with the other POIs and is counted among them, then stands after the starter, at least its minimum distance from the starter's anchor

#### Scenario: One that fits nowhere
- **GIVEN** a required POI placed last whose anchor terrain the island does not have
- **WHEN** the island's POIs, starters and POIs placed last are placed
- **THEN** the attempt fails for it, so the island is drawn again
