## MODIFIED Requirements

### Requirement: A thief is named
When a creature takes an item out of a player's bag, the HUD of that player alone SHALL show on the notice row, as an alert, which creature took it and what it took ("Gaviota te llevó: Coco."). The first theft of each kind of thief in a run adds how to keep the next one, from the creature's data (`theft_tip`), when it has one. The host tells the robbed player's peer; a theft from the ground shows nothing. Solo the same.

#### Scenario: Solo, a gull and the coconut
- **GIVEN** one offline player working with a coconut in the bag
- **WHEN** a seagull swoops and takes it
- **THEN** the notice reads "Gaviota te llevó: Coco. Espántala primero, o lleva la comida en una jaba amarrá."
- **AND** the next coconut a gull takes reads "Gaviota te llevó: Coco." alone

#### Scenario: A client is robbed
- **GIVEN** a host and a client
- **WHEN** a seagull takes the client's coconut
- **THEN** the client's notice names it and the host's shows nothing

#### Scenario: What the gull's card says is what it does, solo
- **GIVEN** one offline player with a coconut in the last slot of the bag, another item selected, 4 tiles from a gull's nest, and then the same coconut in a tied bundle
- **WHEN** the gull looks for food
- **THEN** it takes the loose one and leaves the bundle, as its card and the libreta's note say
