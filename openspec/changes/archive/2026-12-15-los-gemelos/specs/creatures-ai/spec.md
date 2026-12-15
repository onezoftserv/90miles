# Spec Delta

## ADDED Requirements

### Requirement: Hazards in the shallows
A hazard that never moves and stands in the shallows (the urchins, the stingray) SHALL treat a player swimming or diving on a shallows cell as wading onto it, since the feet reach the bottom there; only a swimmer in deeper water SHALL pass over a hazard. In the water a crouch is a dive, so a player who dives, or swims with crouch still held after the dive ran out, SHALL count as crouching for a hazard's crouching counter (the stingray's shuffle). A hazard with no crouching counter (the urchins) SHALL prick a diver in the shallows as it pricks a wader. With exactly 1 player, offline, a lone player wading into a stingray is stung and one holding crouch is spared.

#### Scenario: A lone wader is stung
- **GIVEN** one offline player, barefoot, on the beach beside shallows where a stingray is buried
- **WHEN** they walk into the shallows and onto it
- **THEN** they are stung once: they lose the stingray's damage and bleed

#### Scenario: A lone player holding crouch shuffles past
- **GIVEN** one offline player, barefoot, on the same beach
- **WHEN** they hold crouch and move into the shallows and onto the stingray
- **THEN** they are not stung, and the stingray counts one shuffle

#### Scenario: Crouch held after the dive ran out
- **GIVEN** one offline player in the shallows who has held crouch longer than a dive lasts
- **WHEN** they move onto a stingray with crouch still held
- **THEN** they are not stung

#### Scenario: Deep water passes over
- **GIVEN** one offline player swimming in deep water
- **WHEN** they swim over a hazard standing there
- **THEN** nothing happens

#### Scenario: The urchins care for no shuffle
- **GIVEN** one offline player, barefoot, diving in the shallows
- **WHEN** they dive onto an urchin field
- **THEN** they are pricked and bleed
