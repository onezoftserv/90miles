# Spec Delta

## ADDED Requirements

### Requirement: Telling the fishing village
On a coast cay that drew the village, this peer's own player SHALL say "Casas de pescadores y ni un alma. Aquí se fue hasta el perro." ("Fishermen's houses and not a soul. Even the dog left from here.") once, as any variant's landing line is told, and the map page names the island "El caserío" ("The fishing village") with the village's description. A standard coast cay says no variant line. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands in the village
- **GIVEN** a 1-player run, offline, landing on island 2 `coast_cay`, variant `caserio`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the village's line once, and the map page names the island "El caserío"

#### Scenario: The bunker says nothing new
- **GIVEN** a 1-player run, offline, landing on the standard coast cay
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said and the map page names the island "El cayo de la costa"
