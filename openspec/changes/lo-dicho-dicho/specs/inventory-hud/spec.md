## MODIFIED Requirements

### Requirement: A use that leaves the island says so and is held
An item whose use starts a way off the island SHALL name it on the bag line by where it takes the player ("Irse a nado" for the binoculars, "Zarpar" for the sail board), and the use SHALL be a hold of 1.5 s, as the other ways off are. A tap changes nothing and reads that the key is held. With "Un toque en vez de mantener la tecla" on, as on a phone's first launch, the tap begins the 1.5 s by itself, the ring on the slot shows them, and a second tap before they are over stops it. Exactly 1 player, offline, the same.

#### Scenario: Solo, a tap to look through the binoculars
- **GIVEN** one offline player, rested, on a clear day, with the binoculars in hand and "Un toque en vez de mantener la tecla" off
- **WHEN** they tap the use button
- **THEN** they are still on the island, and the notice says to hold it

#### Scenario: Solo, one press instead of holding
- **GIVEN** exactly one offline player with that option on and the binoculars in hand
- **WHEN** they tap the use button, and tap it again within 1.5 s
- **THEN** they are still on the island; with no second tap they swim for the next cay

#### Scenario: Solo, held
- **WHEN** they hold it for 1.5 s
- **THEN** they swim for the next cay

## ADDED Requirements

### Requirement: A whole raft with a name
The work point of a beached raft at its maximum SHALL read "Ponerle algo a" and the raft's name when it has one ("Ponerle algo a La Ya Casi"; "Fit something to La Ya Casi"), and "Arreglar" and the name while there is something to mend. Exactly 1 player, offline, the same.

#### Scenario: Solo, a whole raft with a name
- **GIVEN** one offline player whose raft is called La Ya Casi
- **WHEN** they stand at its work point with the raft at 100, and with it at 40
- **THEN** the prompt reads "[E] Ponerle algo a La Ya Casi", and "[E] Arreglar La Ya Casi"
