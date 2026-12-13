## ADDED Requirements

### Requirement: The trade wind blows on the island
On an island, while the current weather is one of the sound bank's `breeze_weathers` (the trade wind), the wind loop SHALL play at the bank's `wind_breeze` level. Riding a crossing keeps the crossing's wind level and a squall keeps its own, whichever is louder; in calm on an island the wind stays silent. The level is sound only and never changes the simulation. It sounds the same with exactly 1 player, offline.

#### Scenario: A breeze ashore
- **GIVEN** one offline player on an island in calm weather, the wind silent
- **WHEN** the trade wind starts
- **THEN** the wind loop plays at `wind_breeze`, and when calm returns it is silent again

#### Scenario: Louder at sea and in a squall
- **GIVEN** the trade wind blowing
- **WHEN** the levels are read for a rider on a crossing, and for a player in a squall
- **THEN** the wind plays at the crossing's level and at the squall's level, not at `wind_breeze`
