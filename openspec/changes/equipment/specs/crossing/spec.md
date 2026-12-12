# Spec Delta

## ADDED Requirements

### Requirement: The lure brings more bites
When the host rolls the stern line's bites at a crossing's setup, it SHALL multiply their count by the best line-fishing rate among the living riders (a lure carried: ×2), rounded, and place them apart from each other and the crossing's ends as before, as many as fit. With no lure aboard the roll is unchanged. Solo alternative: none needed; the lone rider's lure counts.

#### Scenario: Solo with a lure
- **GIVEN** 1 player, offline, on a raft crossing of 150 s, carrying a lure, with a stern line whose tuning rolls 1 bite
- **WHEN** the host rolls the bites
- **THEN** there are 2 bites, apart from each other and from the crossing's ends

### Requirement: A worn life vest keeps a rider afloat
A rider in the water at sea with no energy left SHALL take no drowning harm while wearing an item with FLOAT_AT_ZERO_ENERGY (the life vest). The vest is put on before the launch: item uses are refused at sea. Solo alternative: none needed.

#### Scenario: Solo in the water with no energy
- **GIVEN** 1 player, offline, in the water on a crossing with 0 energy, wearing the life vest
- **WHEN** 10 s pass
- **THEN** their health is unchanged, and without the vest it would fall
