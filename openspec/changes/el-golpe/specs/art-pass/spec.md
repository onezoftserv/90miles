# Spec Delta

## ADDED Requirements

### Requirement: A swing shows what is swung
When a player swings, every peer SHALL draw the item that was in their hand as the swing began sweeping with the swing's arc; a bare-hand swing SHALL draw the arc alone. Drawing only. Solo alternative: none needed.

#### Scenario: Solo, a spear swing
- **GIVEN** exactly one offline player holding a spear
- **WHEN** they swing
- **THEN** the swing drawn on them carries the spear's icon, moving through the arc

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand swings
- **THEN** only the arc is drawn
