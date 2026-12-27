## ADDED Requirements

### Requirement: The map keeps its hint
The card of the map in a player's bag SHALL show the map's text with the hint in its landmark slot, the same words that the note gave when it was picked up ("Map hint"), in the player's language, and never the empty slot. The same with exactly 1 player, offline.

#### Scenario: Solo, reading it again
- **GIVEN** one offline player who picked up the map and closed its note
- **WHEN** they look at the map's card in their bag
- **THEN** it says where the compass hides, with the palm phrase and no "{pista}"
