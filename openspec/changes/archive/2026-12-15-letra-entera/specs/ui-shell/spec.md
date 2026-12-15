# Spec Delta

## ADDED Requirements

### Requirement: The island's warnings stay on the island
A player away from the island (launched by a route, at sea or waiting on the next shore, or held off it as a taken captive) SHALL NOT be shown the island's raid warning or raid line, a patrol or squad call window, or the patrol's horizon chip, and SHALL NOT hear its landing steps. A warning or call on show as they leave SHALL go. Teammates still on the island see and hear them as before.

#### Scenario: Solo, launched while a raid gathers
- **GIVEN** a 1-player run with a raid gathered at its nest and the warning on the notice row, offline
- **WHEN** the player launches the raft
- **THEN** the warning leaves the row and does not come back while they are at sea

#### Scenario: Solo, launched while the patrol boat is on the horizon
- **GIVEN** a 1-player run at night with the patrol boat's horizon light on the band and its call in a window, offline
- **WHEN** the player launches the raft
- **THEN** the chip and the window go, and a new call from the boat opens no window
