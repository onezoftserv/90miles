# Spec Delta

## ADDED Requirements

### Requirement: A bundle floats
A sealed bundle (`jaba_amarrada`) SHALL never be lost to a fall into the sea: its item is flagged `kept_overboard`, so a rider who falls in with it in hand still holds it, with everything inside, where a loose item would float away. Solo is the same rule.

#### Scenario: Solo falls in with the bundle in hand
- **GIVEN** one offline rider on a crossing with a bundle in hand
- **WHEN** they are thrown into the sea
- **THEN** the bundle is still in their inventory with what was tied up in it
