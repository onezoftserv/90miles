## ADDED Requirements

### Requirement: Someone who shows the ways out
An effect of kind `REVEAL_ROUTES` applied to a player SHALL, on the host, discover up to `count` routes their island offers that nobody has found, the last offered first, and tell every peer as for any found route. On an island with nothing hidden it does nothing. Solo: the same.

#### Scenario: Solo, the tarp
- **GIVEN** one offline player who hands Yamilé a tarp on a mangrove key with hidden routes
- **WHEN** she takes it
- **THEN** every route the key offers is discovered
