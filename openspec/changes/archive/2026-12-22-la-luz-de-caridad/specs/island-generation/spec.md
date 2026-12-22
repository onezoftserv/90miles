## MODIFIED Requirements

### Requirement: What a chain variant changes
A chain variant SHALL change only what it lists: the island's name and description, the NPCs who do not stand on it, the standing fittings that start broken, and a line each player says on landing; and what other data names it for: a point of interest's generator that stands only on it, and found pages laid only on it. Everything else the chain gives (its POIs, routes, creatures, weather, boss and pick-ups) is the same as on the standard island. With exactly 1 player the same holds.

#### Scenario: The dark lighthouse keeps the chain's places
- **GIVEN** a 1-player run, offline, on island 4 `lighthouse_caridad`, variant `apagado`
- **WHEN** the island is built
- **THEN** the keeper's house, the tower, the well, the dock and the old garden stand, the house's rope lies within 3 tiles of it, the island offers its chain's routes, and the map page names the island "El faro a oscuras"

## ADDED Requirements

### Requirement: The dark lighthouse's lamp
The tower of the dark lighthouse SHALL hold a lamp that any player can light: with a fuel jug in hand, a 6 s hold at the tower pours the jug in whole and lights it, at any hour. It burns five days on a full jug, cannot be put out, and lights the foot of the tower at night. Lighting it sets the run flag `faro_prendido` for every peer. A player with no jug in hand, or at a lit lamp, is offered the climb as on the standard island. The standard lighthouse has no such lamp: hers is lit through *El queroseno*. Solo: the lone player lights it alone.

#### Scenario: Solo lights it by day
- **GIVEN** a 1-player run, offline, on the dark lighthouse by day, a fuel jug in the player's hand
- **WHEN** the player holds interact at the tower for 6 s
- **THEN** the jug is spent, the lamp burns, and `faro_prendido` is set

#### Scenario: Without a jug the tower is climbed
- **GIVEN** a player at the dark lighthouse's tower with no jug in hand
- **WHEN** the player looks for what the interact button does
- **THEN** it is the climb

#### Scenario: A client lights it for everyone
- **GIVEN** a host and a client on the dark lighthouse, the client's player with a jug in hand
- **WHEN** that player lights the lamp
- **THEN** both peers show it lit and both hold `faro_prendido`

#### Scenario: The standard tower has none
- **GIVEN** the standard lighthouse key
- **WHEN** its fittings are stood
- **THEN** its tower has a lookout and no lamp
