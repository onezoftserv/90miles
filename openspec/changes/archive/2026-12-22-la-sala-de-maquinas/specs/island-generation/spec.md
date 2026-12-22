## ADDED Requirements

### Requirement: The flooded engine room
The freighter's flooded engine room SHALL hold an outboard at the bottom, under the middle of its deep water (the plan's spot `motor`). Three dives raise it. A dive counts once when it spends 3 s on deep water within 1.25 tiles of that middle; the party's dives add up and are kept for the stay. At the third the host lays the outboard as a heavy find on the catwalk, on every peer. The notice row tells each dive that counts and the one that raises it, and a creak is heard from the room. A joiner finds the count as it stands, told as no news. One offline player makes the three dives and drags the outboard out alone.

#### Scenario: Solo, three dives
- **GIVEN** one offline player over the engine with the energy for it
- **WHEN** they dive three times for 3.5 s, coming up between
- **THEN** the notice row says 1/3, then 2/3, then that the motor is up, and the outboard lies on the catwalk

#### Scenario: Solo, out through the ship
- **GIVEN** the outboard on the catwalk and one offline player on all fours
- **WHEN** they drag it forward over the rotten passage
- **THEN** it reaches the camp in the bow and no plate gives

#### Scenario: Two divers and a joiner
- **GIVEN** a host and a client who make the three dives between them
- **WHEN** a third player joins
- **THEN** both the first two saw every dive counted, and the third finds the outboard on the catwalk and the engine without it

### Requirement: The dives' place on a ship
A POI that stands on a ship MAY name the spot of the ship's plan where its dives are made; the content check SHALL name a spot the plan lacks, a called creature with no range to hunt in, a sound the bank lacks, and any of these on a POI with no dives. With no spot named, the dives are made at the middle of the water the POI stands by, as at the blue hole.

#### Scenario: A spot the plan lacks
- **GIVEN** a ship's plan without the spot its POI's dives name
- **WHEN** the content is checked
- **THEN** the check names the POI and the spot

#### Scenario: Every seed
- **GIVEN** shipwreck reefs of six seeds
- **WHEN** the engine room's dives are furnished
- **THEN** each has its middle on deep water joined to the open sea, and its outboard's place on the catwalk

### Requirement: The engine room's warning
A second warning SHALL be painted on the bulkhead by the catwalk: that there is a motor below and three dives raise it, that the noise brings her, and that she does not fit against the wall.

#### Scenario: Read before the first dive
- **GIVEN** one offline player at the after end of the passage
- **WHEN** they look at the bulkhead
- **THEN** the warning reads in their language
