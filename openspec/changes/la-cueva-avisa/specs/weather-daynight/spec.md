## ADDED Requirements

### Requirement: The cave's tide is told
On an island whose cave has an inner chamber with its crevice not yet searched, each peer's own player SHALL say, once an island each, within 5 tiles of the crevice: at high tide, that the back is full of water and opens at low tide (not after the other line was said); at low tide, that it is dry and has a crack in the rock. A player standing in the chamber in the tide's warning time before the flood SHALL say once that tide that the water is coming in. A player the flood catches there SHALL say so on their own screen, with the name of what it took from their hand, if anything; the host tells a caught client. None of it changes what the tide does, takes or holds. With exactly 1 player, offline, it SHALL be the same and nothing is sent.

#### Scenario: Solo, first at high tide and then at low
- **WHEN** a lone player comes to the back of the cave at high tide and is there again at low tide
- **THEN** they say once that it is full of water, and once that it is dry

#### Scenario: The turn is near
- **WHEN** a player stands in the chamber 40 s before the flood
- **THEN** they say the water is coming in

#### Scenario: Caught with rope in hand
- **WHEN** the flood catches them and takes 1 rope
- **THEN** they say the tide caught them and that the sea took the rope

#### Scenario: A client is caught
- **WHEN** a client's player is in the chamber at the flood
- **THEN** that client's player says so, and the host's says nothing

#### Scenario: Searched already
- **WHEN** a player comes near a crevice somebody searched
- **THEN** nothing is said of it
