## ADDED Requirements

### Requirement: Raft work comes before the launch
At a built raft the button SHALL go to its work and not to its launch, from any side along the whole drawn raft, while the raft is under 30 integrity, or while a job is laid that this player can take further: every input is in and they have the strength for it, or they have something it lacks, in the bag or a heavy find by the raft. Otherwise the launch keeps the button at the raft's own cell. Each player's button follows their own bag. Solo the same.

#### Scenario: Solo, a raft that will not sail
- **GIVEN** one offline player with nothing in the bag, and a beached raft at 10 of 100
- **WHEN** they stand at any side of it, its own cell included, and press interact
- **THEN** the prompt read "[E] Arreglar la balsa" with "La balsa no aguanta otro viaje: primero el remiendo.", and the raft's list opens

#### Scenario: Solo, the rope they went to fetch
- **GIVEN** one offline player whose raft at 45 of 100 has a mend with its wood in and no rope
- **WHEN** they come back with a rope to the raft's own cell and press interact twice
- **THEN** the prompt read "[E] Trabajar en Remiendo", the rope goes in, the mend is worked and the raft does not leave

#### Scenario: Solo, nothing for it
- **GIVEN** the same raft and mend, and the player with no rope
- **WHEN** they stand at the raft's own cell
- **THEN** the prompt reads "[E] Zarpar en la balsa"; launching gives the wood back

#### Scenario: Two players, two buttons
- **GIVEN** a host with no rope and a client with one at a raft whose mend lacks its rope
- **WHEN** both stand at the raft's own cell
- **THEN** the host's prompt is the launch and the client's is the mend

### Requirement: A raft too loose to sail keeps her mend free
While a raft is under 30 integrity, any job but the plain mend (the one every player knows) SHALL be laid only by a player who has all its materials, in the bag or as heavy finds by the raft: no launch can take a job off her there, so one laid for nothing would keep the mend out for good. The raft's list refuses that row as the workbench does, with "Te faltan materiales.", and the host decides it. Solo the same.

#### Scenario: Solo, a fitting for nothing
- **GIVEN** one offline player with an empty bag at a beached raft at 10 of 100
- **WHEN** they choose "Toldo" and then "Remiendo" in the raft's list
- **THEN** the first shakes with "Te faltan materiales." and lays nothing, and the second lays the mend

#### Scenario: Solo, a fitting they can fill
- **GIVEN** the same player with the toldo's 2 driftwood and 1 tarp
- **WHEN** they choose "Toldo", work it, and then choose "Remiendo"
- **THEN** the raft has its toldo, and the mend is laid and can be worked

### Requirement: A choice in the raft's list brings its materials
When a player chooses a job in the raft's list, the host SHALL lay the job and put in at once what that player has for it, by the same rule as a press on it and as their deposit. With everything in, their next press works. A client sends only the choice. This is for the raft's jobs alone: a site laid from the workbench waits for its first press, because it lies where the player is not yet standing. With exactly 1 player, offline, the same.

#### Scenario: Solo, one choice and one press
- **GIVEN** one offline player with 1 driftwood and 1 rope at a beached raft at 10 of 100
- **WHEN** they choose "Remiendo" and press interact once
- **THEN** both are in after the choice, and the press starts the 10 s of work

#### Scenario: A client chooses
- **GIVEN** a host and a client with 1 driftwood at the raft
- **WHEN** the client chooses "Remiendo"
- **THEN** both peers show the mend with its wood in, and the client's bag is empty

## MODIFIED Requirements

### Requirement: A launch ends an unfinished job
When a raft launches with an unfinished job, the host SHALL end the job and give each deposited item back to the player who deposited it, or drop it on the raft's cell when that player's inventory is full. Work done on it is lost. A job never makes a launch be refused, but whoever can take it further has it on the button before the launch ("Raft work comes before the launch"). With exactly 1 player, the deposits go back to that player.

#### Scenario: Solo launches in the middle of a mend
- **GIVEN** a 1-player run whose beached raft is at 60 of 100 with an unfinished mend holding the player's 1 driftwood and no rope
- **WHEN** the player launches the raft
- **THEN** the crossing starts at 60 of 100 and the driftwood is back in the player's inventory

### Requirement: Tying the raft down
On an island whose hurricane has not come in yet (the storm key, from the landing until the storm starts), a raft that is not tied down SHALL offer a job at its work point, "Amarrar la balsa": 2 rope and 3 s of work, fed and worked by anyone as a mend is. When the job is done the raft is tied, and it stays tied until it sails. When the hurricane comes in, a raft that is not tied down is smashed: it is gone with its fittings, and its locker's stacks, 2 driftwood and 1 rope lie where it stood; a tied raft loses the hurricane's damage to a tied raft (25) of its integrity, never below 5, and keeps everything else, but for an unfinished job that is not the plain mend when it is left under 30: that one ends and its materials go back as at a launch ("A raft too loose to sail keeps her mend free"). The raft's site stays, so a raft can be built again there. The tie and the smash are host state that every client and a late joiner see. With exactly 1 player, offline, the lone player ties the raft down alone.

#### Scenario: Solo ties the raft down
- **GIVEN** one offline player on the storm key with 2 rope beside their raft at 70 integrity, the hurricane warned
- **WHEN** they choose "Amarrar la balsa" at the raft's work point, feed it the 2 rope and work it 3 s, and later the hurricane comes in
- **THEN** the raft is tied, the 2 rope are gone, and when the storm came in the raft lost 25 and stands at 45

#### Scenario: An untied raft is smashed
- **GIVEN** one offline player whose raft is not tied down when the hurricane comes in
- **WHEN** the storm comes in
- **THEN** the raft is gone, 2 driftwood and 1 rope lie where it stood, and the raft's site takes a new raft's parts

#### Scenario: No tie where no hurricane is coming
- **GIVEN** one offline player at a raft on a reef, and on the storm key after the hurricane has come in
- **WHEN** they open the raft's jobs
- **THEN** "Amarrar la balsa" is not among them

#### Scenario: Solo, after the storm
- **GIVEN** one offline player whose tied raft stands at 40 with an unfinished toldo holding 2 driftwood
- **WHEN** the hurricane comes in and leaves her at 15
- **THEN** the toldo's job is gone, the driftwood is back, and a mend can be laid
