# Spec Delta

## ADDED Requirements

### Requirement: A companion who hides the party
The spot meter's Stealth bonus SHALL add the PATROL_SPOT_TIME modifiers of the living companions whose skill range reaches the player (the best one each), on the host when the meters step and on every peer for the player's spot eye. El Chino adds 1.5 seconds within 6 tiles, so a patrol's 2-second spot takes 3.5 seconds beside him. A dead companion, or one out of range, adds nothing.

#### Scenario: Lit beside him
- **GIVEN** one offline player lit by a patrol's cone with El Chino a tile away
- **WHEN** two seconds pass
- **THEN** they are not spotted yet, and are spotted after three and a half
