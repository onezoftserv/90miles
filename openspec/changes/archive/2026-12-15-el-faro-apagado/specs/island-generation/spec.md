# Spec Delta

## ADDED Requirements

### Requirement: Chain variants
A chain MAY list variants. When a run generates a chain's island, its variant SHALL be drawn from the run seed, the island's index and the chain id, weighing the chain's own weight (the standard) against each variant's weight; a weight of 0 is never drawn. Run seed 0 always gives the standard. The draw has its own dice: the island's ground, places, pick-ups and landings are the same whichever variant comes. With exactly 1 player, offline, the same draw holds.

#### Scenario: The same variant every time
- **GIVEN** the shipped `lighthouse_caridad` chain, island index 4 and a run seed
- **WHEN** its island is generated twice, and once more after the island cache is cleared
- **THEN** all three islands have the same variant

#### Scenario: Seed 0 is the standard
- **GIVEN** the shipped `lighthouse_caridad` chain
- **WHEN** its island is generated for run seed 0 at island index 4
- **THEN** the island has no variant: it is the standard lighthouse key

#### Scenario: The weights hold over many runs
- **GIVEN** the shipped `lighthouse_caridad` chain (standard 1.0, the dark lighthouse 0.35)
- **WHEN** the variant is drawn at island index 4 for run seeds 1 to 400
- **THEN** the dark lighthouse comes on 20% to 32% of them and the standard on the rest

#### Scenario: The ground does not change with the variant
- **GIVEN** a run seed whose lighthouse key draws the dark lighthouse
- **WHEN** that island is compared with the same seed's island generated with the variant left out
- **THEN** every row, pick-up, landing, standing POI and route is the same

### Requirement: Every peer reads the same variant
A variant island's canonical text SHALL name its variant in one `variant <id>` line, and parsing that text SHALL give back the same variant; a standard island's text, and so its island hash, stays exactly as it was before variants. A text naming a variant its chain does not list does not read. A client and a joiner build the variant from the run seed like the host, and when the host sends the island's text they read the variant from it.

#### Scenario: The text round trip
- **GIVEN** a generated dark lighthouse island
- **WHEN** its text is written and parsed back
- **THEN** the parsed island has the variant `apagado`, the same name and description, and the same island hash

#### Scenario: A standard island keeps its hash
- **GIVEN** run seeds whose lighthouse key draws the standard
- **WHEN** their islands are generated
- **THEN** their texts have no `variant` line and their hashes are the ones the island had without variants

#### Scenario: A made-up variant is refused
- **GIVEN** a dark lighthouse island's text with its variant line changed to `variant inventado`
- **WHEN** a peer parses it
- **THEN** the text does not read

### Requirement: What a chain variant changes
A chain variant SHALL change only what it lists: the island's name and description, the NPCs who do not stand on it, the standing fittings that start broken, and a line each player says on landing. Everything else the chain gives (its POIs, routes, creatures, weather, boss and pick-ups) is the same as on the standard island. With exactly 1 player the same holds.

#### Scenario: The dark lighthouse keeps the chain's places
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island is built
- **THEN** the keeper's house, the tower, the well, the dock and the old garden stand, the house's rope lies within 3 tiles of it, the island offers its chain's routes, and the map page names the island "El faro a oscuras"

### Requirement: The dark lighthouse
The lighthouse key `lighthouse_caridad` SHALL list the variant `apagado`, the dark lighthouse, at weight 0.35 against the standard's 1.0: about one lighthouse in four (docs/ISLANDS.md "Chain variants", the lighthouse's Variant B, which gave no weight). On it Caridad does not stand in the keeper's house, which is still the island's shelter with its rope, and the well starts broken: its bucket rope has rotted and the bucket lies at the bottom. With exactly 1 player the same holds.

#### Scenario: Solo lands on the dark lighthouse
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded
- **THEN** Caridad stands nowhere on the island, the keeper's house shelters the player, and the well gives no cup when used

### Requirement: Fixing the broken well
A broken well SHALL give no water. A player with a rope in their inventory holds interact at it for 6 s to fix it: the rope is spent and the well works as the lighthouse well from then on (one cup up every 20 s, never dry). A companion who mends faster standing within their skill range of the well (Papo, ×2) divides the hold by that factor. A player with no rope gets nothing and keeps nothing spent. The host keeps the well broken or fixed; every client in the run hears the fix, and a joiner reads it with the join state. This changes docs/ISLANDS.md "Chain variants" ("pump broken; Papo fixes it"): any player fixes it, and Papo only shortens the hold. With exactly 1 player, offline, the lone player fixes it the same way.

#### Scenario: Solo fixes the well with the house's rope
- **GIVEN** a 1-player run, offline, on the dark lighthouse, the player carrying the rope from the keeper's house
- **WHEN** the player holds interact at the well for 6 s, then draws
- **THEN** the rope is gone from the inventory, the well is fixed, and the draw gives 1 well cup

#### Scenario: No rope, no fix
- **GIVEN** a player on the dark lighthouse with no rope
- **WHEN** the player holds interact at the broken well for 6 s
- **THEN** the well stays broken and the player's inventory is unchanged

#### Scenario: Papo shortens the hold
- **GIVEN** a player with a rope at the broken well and Papo, a companion with REPAIR_SPEED ×2, standing within his skill range of it
- **WHEN** the player holds interact
- **THEN** the hold takes 3 s

#### Scenario: A client fixes the well
- **GIVEN** a host and a client on the dark lighthouse, the client carrying a rope
- **WHEN** the client fixes the well
- **THEN** the host spends the client's rope and both peers show the well fixed with its bucket up

#### Scenario: A joiner finds it fixed
- **GIVEN** a host who fixed the well on the dark lighthouse
- **WHEN** a client joins the run on that island
- **THEN** the joiner's well is fixed and shows the host's bucket
