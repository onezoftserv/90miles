# Spec delta: weather-daynight

## ADDED Requirements

### Requirement: The fog's edge
The fog on screen SHALL close in banks: from half the player's sight outwards grey rises in whole dithered steps, pushed in and out by banks that lie on the ground and drift, so the edge is no ring; at the end of the sight it is thick enough that nothing shows through. Past it the banks differ in shade only. Each peer draws its own; nothing in the simulation reads it. With exactly 1 player, offline, it is the same.

#### Scenario: Walking in fog
- **GIVEN** one offline player in fog, seeing 8 tiles
- **WHEN** they walk along a shore
- **THEN** the ground near them is clear, tongues of grey cross it further out as they pass, and beyond 8 tiles there is only grey
