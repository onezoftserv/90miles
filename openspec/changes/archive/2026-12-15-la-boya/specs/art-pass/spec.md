# Spec Delta

## ADDED Requirements

### Requirement: The buoy's art
The steel deck SHALL be drawn on the plain layer with tiles of its own: a row of `plain.png` and a block of `plain_shore.png`, recoloured from the wreck interior's planks into grey steel plates with rivets and rust in the master palette, so a deck cell beside water shows the deck's edge and a flooded deck cell is drawn as shallows. The mast is drawn by its own sign look (`boya`): a yellow-painted mast with its dark lamp and the painted channel, 16×32 like the piling. The art never changes the simulation.

#### Scenario: Every terrain kind has its tiles
- **GIVEN** the terrain art table
- **WHEN** the steel deck is looked up
- **THEN** it has a layer, a plain row and a shore block, and the art check reports no problem
