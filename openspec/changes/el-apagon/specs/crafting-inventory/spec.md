## ADDED Requirements

### Requirement: A fixed light
A fitting that lights a place while it runs (the resort's generator) SHALL be a lit light in a lit phase, as a lamp is: the light keeper stands its light where the fitting says, on every peer, with the numbers of the fitting's own light kind (the generator's: 6.5 tiles of light, a crab radius of 5 tiles, seen from 18 tiles), and takes it away when the fitting stops, is cut or the phase is no longer lit. It burns no item: the fitting keeps its own fuel. The raid's crabs and the feral dogs keep out of its crab radius and a player in it is sheltered from them, and a patrol in sight makes out a player standing in its pool, as with any lit light.

#### Scenario: The dogs keep off the lit hotel
- **GIVEN** one offline player on the resort at night inside the hotel, the generator running
- **WHEN** the pack prowls for 60 s
- **THEN** no dog came within 5 tiles of the hotel's light and the player was not bitten

#### Scenario: Gone with the generator
- **GIVEN** the hotel's light standing
- **WHEN** the generator stops
- **THEN** the light keeper holds no light for it
