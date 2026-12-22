## MODIFIED Requirements

### Requirement: Telling the fishing village
On a coast cay that drew the village, this peer's own player SHALL say "Pa'l este hay un caserío. El que tenía bote ya se fue. El que no, hizo uno." ("There's a fishing village to the east. Whoever had a boat left. Whoever didn't, made one.") once, as any variant's landing line is told, and the map page names the island "El caserío" ("The fishing village") with the village's description. A standard coast cay says no variant line. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands in the village
- **GIVEN** a 1-player run, offline, landing on island 2 `coast_cay`, variant `caserio`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says the village's line once, and the map page names the island "El caserío"

#### Scenario: The bunker says nothing new
- **GIVEN** a 1-player run, offline, landing on the standard coast cay
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said and the map page names the island "El cayo de la costa"

#### Scenario: Solo with company
- **GIVEN** one offline player landing in the village with the other balseros camped by the landing
- **WHEN** the line is said
- **THEN** it does not say that nobody is there, and the houses lie the way it says
