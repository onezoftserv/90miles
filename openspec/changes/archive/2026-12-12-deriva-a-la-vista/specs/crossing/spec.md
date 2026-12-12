# Spec Delta

## ADDED Requirements

### Requirement: Drift seen at sea
On a route that drifts, every peer SHALL draw the crossing's sea and its crests slid west under the vessel by the drift's offset, wrapped so the water never shows a seam, so a vessel pushed east is seen carried over the water. The look SHALL never move the deck, the riders, the hazards or any point. A route with no current SHALL never slide. The same holds with exactly 1 player.

#### Scenario: A lone rider's raft slides east
- **GIVEN** exactly one player, offline, aboard a tarp-sail raft in the trade wind
- **WHEN** 2 s pass
- **THEN** the drift's offset is above 0, and the sea and the crests are drawn slid west by it

#### Scenario: The coast raft's sea stands
- **GIVEN** a 1-player raft crossing on the coast route
- **WHEN** 5 s pass with the rider in the water
- **THEN** the drift's reason is none and the sea is not slid

### Requirement: Drift reason on every peer
The drift's reason (no current, the whole push, the steered share, held by a navigator, the wrong wind) SHALL be the host's and SHALL reach every peer in the crossing's play state as soon as it changes. A client SHALL run the offset forward at that reason's rate between messages, never past the overshoot line, and SHALL take the host's offset on every message. A malformed reason SHALL be ignored.

#### Scenario: A client hears the reason change
- **GIVEN** a host and a client on a Gulf Stream crossing with a navigator aboard
- **WHEN** the navigator loses what made them one
- **THEN** the client's drift reason turns to steered and its offset grows between messages, staying with the host's

### Requirement: Drift gauge on the crossing HUD
On a route that drifts, the crossing HUD's strip SHALL grow a drift gauge under its track that fills east with the share of the way to the overshoot line, orange and then alert red at the tuning's warn share, and the line row SHALL move down under the grown strip. On a route with no current the strip SHALL be as before.

#### Scenario: The coast strip is unchanged
- **GIVEN** a 1-player raft crossing on the coast route
- **WHEN** the HUD lays out
- **THEN** the strip has its usual rect and no drift gauge

### Requirement: Overshoot warning line
While the vessel is still pushed and has drifted at least the warn share, the crossing HUD's line SHALL say "¡Nos vamos pa'l este!". When a navigator aboard starts holding the course it SHALL say "¡Rumbo aguantao, asere!" for the usual line time, and no warning SHALL show while the course is held. The drift line SHALL come after every other line, and both SHALL fit the row (at most 29 characters). The same holds with exactly 1 player.

#### Scenario: A lone rider is warned and a navigator cancels it
- **GIVEN** exactly one player, offline, steering a tarp-sail raft just short of the warn share
- **WHEN** the raft drifts past it, and then the rider takes the compass and the charts
- **THEN** the line says "¡Nos vamos pa'l este!" and the gauge is alert red, then "¡Rumbo aguantao, asere!", then nothing once the tell's time is up, and the raft drifts no more
