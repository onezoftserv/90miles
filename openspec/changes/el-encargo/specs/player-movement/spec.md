## MODIFIED Requirements

### Requirement: Delivering a heavy find
A carried heavy find that comes within reach of an unfinished build site or raft job whose recipe still needs that item SHALL go into it as one unit, counted as its carrier's deposit, and be gone from the world on every peer. A raft job ended by a launch lays a heavy deposit back beside the raft instead of returning it to an inventory. The drum is the input of the raft fitting *Tanque de flote* (1 drum, 1 rope, 15 s), which adds 30 to the raft's maximum and integrity and rides with the raft. A heavy find left within 2 tiles of any part of the built raft when that raft is launched rides with it, at most one per crossing, Felo's thing ("Felo's thing ashore") before any other, then the aunt's box ("El encargo" of `medidas`), and then the nearest one, and the raft's launch prompt SHALL name it on every peer, say of Felo's thing or of the box that it has no rope on it when it has not, and name one that would stay; it lies beside the raft site of whatever island the raft comes ashore on, the secret cay included, also when the landing takes the raft apart; a find a launch-ended job lays back beside the raft counts. There it SHALL lie on a dry cell with nothing standing on it, within 2 tiles of the raft's length, off the raft's own berth and off the arrow post's cell, near enough to the spot the raft is worked from that a job on the raft takes it without its being dragged; never on that spot, so that interact held there is the raft's. A raft that does not come ashore (lost at sea, or taken by the cutter with its party, sound or not) takes the find with it; what becomes of the box then is in "The box that gets there first" of `medidas`. When a split party's rafts leave one island on two crossings, each find but Felo's thing and the box is kept, and all of them come ashore with the raft that does; those two come ashore with their own raft or not at all ("The big thing on the deck" of `crossing`). A route that leaves the raft on the beach (a swim, the dolphins) takes none. A boat that brings the raft in tow ("A boat tows the raft" of `escape-routes`) brings the find that would have ridden with it, by the same choice, Felo's thing first and then the box: nobody is aboard of it, so no use of it, no swell, no squall and no cutter touches it, and it lands as it lay on the beach, as if it had crossed. Other systems ask the island's keeper for the finds near a point and use one up. One offline player does all of it alone.

#### Scenario: Solo lashes the drum under the raft
- **GIVEN** one offline player who opened the float drum's job on a built raft and put in the rope
- **WHEN** they roll a drum to the job and then work the job for 15 s
- **THEN** the drum went in when it came within reach, never through their inventory, and the raft's maximum is 130 with the fitting on it

#### Scenario: A launch lays it back
- **GIVEN** a float drum job holding a drum
- **WHEN** the job ends unfinished
- **THEN** a drum lies by the raft and nobody carries one in their inventory

#### Scenario: Cargo
- **GIVEN** a battery within 2 tiles of the built raft, a motor beside it and a drum far away, on island 3
- **WHEN** the raft is launched and the party lands on island 4
- **THEN** the nearer of the two alone is gone from island 3 and lies within 2 tiles of the raft on island 4

#### Scenario: A swimmer takes no cargo
- **GIVEN** one offline player with a battery beside their built raft
- **WHEN** they leave by the swim
- **THEN** the battery still lies by the raft

#### Scenario: Solo, to the secret cay
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the needle takes them to the secret cay with the raft whole
- **THEN** the motor lies by the cay's raft site

#### Scenario: Solo, the raft is lost
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the raft breaks up at sea and they reach the next island
- **THEN** no motor lies there, then or after a later crossing

#### Scenario: Solo mends the raft with the motor lying there
- **GIVEN** one offline player whose worn raft brought a motor to a reef
- **WHEN** they stand where the raft is mended from and hold interact
- **THEN** the press is the raft's, and the motor lies beside her untouched

#### Scenario: Solo, at the raft's far end
- **GIVEN** one offline player who left a drum by the raft's land end and a motor three tiles further
- **WHEN** they look at the launch and then sail
- **THEN** the prompt said the drum goes, and it is the drum that lies by the raft on the next island

#### Scenario: Solo, rammed with the raft sound
- **GIVEN** a solo player whose raft carries a motor
- **WHEN** the cutter takes them and the raft was still sound
- **THEN** no motor lies on the island they are set down on, and no raft either

#### Scenario: Solo, two finds and one place
- **GIVEN** one offline player with a drum and the barber's chair within 2 tiles of the built raft
- **WHEN** they stand at the raft, and then launch it
- **THEN** the prompt says "Va en la balsa, y sin soga: el sillón de barbero." and "Se queda en la playa: Tanque de 55.", and the chair alone rides

#### Scenario: Solo, dropped at the raft's inland end
- **GIVEN** one offline player who drags the mattress to the end of the raft that lies farthest from the water and lets go there
- **WHEN** they launch
- **THEN** the mattress rides

#### Scenario: Solo, the aunt's box and a motor
- **GIVEN** one offline player in a run with El encargo, with the box and a motor within 2 tiles of the built raft, the motor nearer
- **WHEN** the raft is launched and lands
- **THEN** the box lies beside the raft on the next island, and the motor stayed
