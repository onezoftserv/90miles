## ADDED Requirements

### Requirement: A tree whose sap burns in the rain
A manchineel tree SHALL grow on the brush of some coast cays and reefs and stay there. While a squall falls, a player standing within its canopy SHALL get Quemao, lasting 10 s after they step out and costing health, which aloe cures. While dry, the tree SHALL do nothing. It cannot be struck.

#### Scenario: A lone player shelters from the squall under the wrong tree
- **GIVEN** one offline player under a manchineel tree on the coast cay
- **WHEN** a squall falls
- **THEN** they are burnt (Quemao) and lose health, and the burn runs 10 s after they step out

#### Scenario: Dry, it is only a tree
- **GIVEN** a lone player under a manchineel tree in calm weather
- **WHEN** time passes
- **THEN** nothing happens to them
