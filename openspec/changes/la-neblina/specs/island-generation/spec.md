## ADDED Requirements

### Requirement: The lookout in the fog
In a weather that hides the islands (fog), a climb at a lookout SHALL find no route, cost nothing and not count as a climb, and every player on the island SHALL read that there is nothing to see until it lifts. The libreta keeps nothing from it.

#### Scenario: One offline player climbs the lighthouse in the fog
- **GIVEN** one offline player with 50 energy on the lighthouse key in fog
- **WHEN** they climb the tower
- **THEN** they still have 50 energy, no route is found and the notice row says why, and once the fog lifts the same climb costs 5 and shows what lies ahead
