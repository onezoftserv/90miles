## MODIFIED Requirements

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, or a standard island whose chain has one (the shipwreck reef), this peer's own player SHALL say it once in a bubble only this peer sees (or, with no standing player of its own, the notice row shows it). Any other island says nothing, and a variant never says the standard's. A joiner hears it on joining. The map page names a variant by its name. Nothing is sent. With exactly 1 player, offline, the lone player says it.

#### Scenario: Solo lands in the dark
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "Esa casa 'tá a oscuras... Aquí no queda nadie." once, and the map page names the island "El faro a oscuras"

#### Scenario: The standard lighthouse says nothing
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said

#### Scenario: Nobody standing to say it
- **GIVEN** a peer whose own player cannot speak (dead, downed or lying at 0 health) when its island turns out to be the dark lighthouse
- **WHEN** the HUD steps
- **THEN** the notice row shows the line and no bubble is drawn

#### Scenario: Solo lands on the shipwreck reef
- **GIVEN** a 1-player run, offline, landing on the standard `wreck_freighter`, with the freighter out of the picture to the east
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "Allá pa'l este se ve un carguero trepa'o en el arrecife. Ahí adentro algo bueno tiene que quedar." once

## ADDED Requirements

### Requirement: A landing line can be read
An island's landing line SHALL show for its reading time (1 s plus 1 s per 15 characters), never under 4 s, in the bubble or on the notice row. The same with exactly 1 player, offline.

#### Scenario: Solo reads the whole line
- **GIVEN** one offline player landing on the shipwreck reef
- **WHEN** the player says the island's line, of a hundred characters
- **THEN** it stays over them for more than seven seconds
