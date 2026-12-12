# Spec Delta

## ADDED Requirements

### Requirement: Wreck sighting look
The lancha varada of the wreck-repair route SHALL be drawn at its sighting from its own sheet: half sunk until bailed, bailed with holes in its side while its care steps go in, mended with plank patches once it takes riders, and nothing once gone. Each look SHALL bob over two 48x32 frames and stand as the fishing boat does. Drawing only: each peer draws the care stage it holds. The same holds with exactly 1 player.

#### Scenario: A lone player watches the wreck mended
- **GIVEN** exactly one player, offline, and the lancha varada's sighting
- **WHEN** it is bailed, then given every care step, then sailed
- **THEN** its look plays sunk, then bailed, then mended, then hides

### Requirement: Route frames by data
A route's own sighting frames and its own deck at sea SHALL be named by route id in the art data, so adding one never needs a script change. Every other route SHALL keep its vessel's frames and deck.

#### Scenario: Other routes keep their vessel's look
- **GIVEN** the fishing boat route
- **WHEN** its sighting and its crossing are drawn
- **THEN** they use the fishing boat's frames and the boat deck

### Requirement: Launch deck at sea
The wreck-repair crossing SHALL draw the mended launch's own deck (the boat deck with its plank patches) in place of the fishing boat's, by the same three integrity frames.

#### Scenario: The mended launch at sea
- **GIVEN** a 1-player wreck-repair crossing at full integrity
- **WHEN** its deck is drawn
- **THEN** it shows the launch deck's whole frame
