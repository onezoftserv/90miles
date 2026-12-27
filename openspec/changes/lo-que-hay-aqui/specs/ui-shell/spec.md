## ADDED Requirements

### Requirement: A goodbye is read whole
What a companion calls out as a vessel leaves (why it will not ride it, or its goodbye) SHALL stay on the screen of whoever leaves for its whole time, not counting while the launch covers the picture, in its window where it was, with no tail, clear of the other windows, also when the companion's island is gone. A new call of an island they have left still opens no window. Solo, offline, the same.

#### Scenario: Solo, Tomás will not ride the raft
- **GIVEN** one offline player with Tomás beside them at the raft
- **WHEN** they launch it and he says why he stays
- **THEN** his words are up once the picture is back, for their whole time, and then go

### Requirement: The plane's question stays on the island
The question the patrol plane puts to whoever sees it come (to hide, or to wave for food) SHALL leave the notice row of a player who is no longer on the island, and any other text on that row SHALL stay. Solo, offline, the same.

#### Scenario: Solo puts to sea under the plane
- **GIVEN** one offline player reading the plane's question on the cay
- **WHEN** they launch
- **THEN** the question leaves the row

### Requirement: Nobody thinks of a fire in the rain
What the player says ashore of low spirits while it rains SHALL name no fire, in at least three ways for each step. A speaker with their own set of lines keeps it (El Recomendado's slogans name no fire). The lesson of being alone in the dark, whose cure is a fire, SHALL wait while it rains, as it does while guards are about, and be said once the rain has stopped if it still holds. Solo, offline, the same.

#### Scenario: Solo at night in the rain
- **GIVEN** one offline player alone in the dark in the rain
- **WHEN** their morale falls under 50 and then under 25
- **THEN** what they say names no fire, and that a fire would do them good is said once the rain has stopped

## MODIFIED Requirements

### Requirement: The island's warnings stay on the island
A player away from the island (launched by a route, at sea or waiting on the next shore, or held off it as a taken captive) SHALL NOT be shown the island's raid warning or raid line, a patrol or squad call window, or the patrol's horizon chip, and SHALL NOT hear its landing steps. A warning or call on show as they leave SHALL go. A companion's words on show as they leave are no such call: whatever they were about, they stay for their time ("A goodbye is read whole"). Teammates still on the island see and hear them as before.

#### Scenario: Solo, launched while a raid gathers
- **GIVEN** a 1-player run with a raid gathered at its nest and the warning on the notice row, offline
- **WHEN** the player launches the raft
- **THEN** the warning leaves the row and does not come back while they are at sea

#### Scenario: Solo, launched while the patrol boat is on the horizon
- **GIVEN** a 1-player run at night with the patrol boat's horizon light on the band and its call in a window, offline
- **WHEN** the player launches the raft
- **THEN** the chip and the window go, and a new call from the boat opens no window
