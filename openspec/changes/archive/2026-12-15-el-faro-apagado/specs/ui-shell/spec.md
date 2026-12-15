# Spec Delta

## ADDED Requirements

### Requirement: Telling a chain variant
When this peer's island is a chain variant with a landing line, this peer's own player SHALL say that line once in a bubble only this peer sees (or, with no standing player of its own, the notice row shows it). A standard island says nothing. A peer that joins on a variant island hears it on joining. The map page names the island by the variant's name. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player says it.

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

### Requirement: The broken well's prompt
At a broken well the interact prompt SHALL say what it needs: with a rope in the player's inventory "Amarrar soga nueva al cubo" ("Tie a new rope to the bucket") with the hold's ring, and without one "Falta una soga para el pozo" ("Needs a rope for the well"), on which a press does nothing. Once the well is fixed the prompt is the lighthouse well's own. With exactly 1 player, offline, the lone player reads the same.

#### Scenario: Solo reads what the well needs
- **GIVEN** a 1-player run, offline, at the broken well of the dark lighthouse with no rope
- **WHEN** the prompt is drawn, then the player picks up a rope and it is drawn again
- **THEN** it reads "Falta una soga para el pozo" first and "Amarrar soga nueva al cubo" with the hold's ring after

#### Scenario: Fixed, it draws
- **GIVEN** the dark lighthouse's well fixed
- **WHEN** a player stands at it with the bucket up
- **THEN** the prompt is the lighthouse well's draw
