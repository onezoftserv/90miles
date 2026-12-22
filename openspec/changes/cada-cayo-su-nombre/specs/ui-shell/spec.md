# ui-shell delta: cada-cayo-su-nombre

## MODIFIED Requirements

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, or a standard island whose chain or shape has one (the shipwreck reef, the lighthouse, the storm cay, each shape of the reef), this peer's own player SHALL say it once in a bubble only this peer sees (the notice row, when that player cannot speak). Any other island says nothing, and a variant never says the standard's. A joiner hears it on joining. The map page names a variant by its name. Nothing is sent. The same with exactly 1 player, offline.

#### Scenario: Solo lands in the dark
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "La casa del farero, allá pa'l este, 'tá a oscuras... Ahí no queda nadie." once, with the way it lies on that island, and the map page names the island "El faro a oscuras"

#### Scenario: The standard lighthouse says nothing
- **GIVEN** a 1-player run, offline, landing on island 4 `lighthouse_caridad`, the standard variant
- **WHEN** the island has loaded and the HUD steps
- **THEN** no variant line is said: they say the chain's own once, "Allá pa'l este 'tá la casa del farero, y hay alguien viviendo ahí.", with the way it lies on that island

#### Scenario: Nobody standing to say it
- **GIVEN** a peer whose own player cannot speak (dead, downed or lying at 0 health) when its island turns out to be the dark lighthouse
- **WHEN** the HUD steps
- **THEN** the notice row shows the line and no bubble is drawn

#### Scenario: Solo lands on the shipwreck reef
- **GIVEN** a 1-player run, offline, landing on the standard `wreck_freighter`, with the freighter out of the picture to the east
- **WHEN** the island has loaded and the HUD steps
- **THEN** the player says "Allá pa'l este se ve un carguero trepao en el arrecife. Ahí adentro algo bueno tiene que quedar." once

#### Scenario: Solo lands on two reefs
- **GIVEN** a 1-player run, offline, whose islands 3 and 5 are plain reefs, a horseshoe and a hook
- **WHEN** each has loaded and the HUD steps
- **THEN** the player says each shape's own line once, with the way its empty raft lies, and the map page names them "El arrecife de la herradura" and "El arrecife del anzuelo"

### Requirement: The way to the place
A landing line that speaks of a place SHALL name the way there from the landing, one of eight (north, northeast, east and so on; between two when the shorter side is at least half the longer), true on every seed: the hotel, the quarry, the blue hole, both faces of the lighthouse and a plain reef's empty raft. On the family's storm cay it says a plank house with people in it stands that way and takes a hurricane, after the storm's own warning. The same with exactly 1 player, offline.

#### Scenario: Solo hears where to ride the storm out
- **GIVEN** one offline player landing on the standard storm cay
- **WHEN** the hurricane's warning has been over them for its whole time
- **THEN** they say "Allá pa'l sur hay una casa de tablas, con gente. Si llevan años aquí, esa casa aguanta un ciclón." with the way it lies on that island

#### Scenario: The way it names gets there
- **GIVEN** the lighthouse cay and the storm cay, both faces, and the quarry, on six run seeds each
- **WHEN** a lone player walks the way the line names
- **THEN** the place comes into the picture
