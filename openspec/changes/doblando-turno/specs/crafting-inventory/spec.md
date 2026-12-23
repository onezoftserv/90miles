## ADDED Requirements

### Requirement: The hotel's cap
The game SHALL know `gorra_del_hotel`: a cap worn on the head, weight 0.2, that keeps some of the sun off (the rate toward sunstroke at 0.85, where the yarey hat has 0.7; data) and that no weather takes off. It comes from the rack at the hotel alone, and only there does it make anybody staff ("On the staff" of `npcs-dialogue`). It is worth nothing to a trader. Whoever lands with it on at the abandoned resort of the storm key has a line about it, once a profile. With exactly 1 player, offline, the same.

#### Scenario: Solo, off the island
- **GIVEN** one offline player who sailed with the cap on
- **WHEN** a patrol sees them on island 3
- **THEN** it treats them as anybody

#### Scenario: Solo, the other hotel
- **GIVEN** one offline player who lands with it on at the abandoned resort
- **WHEN** they are ashore
- **THEN** they say that they are the whole staff there
