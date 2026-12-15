## ADDED Requirements

### Requirement: The radio cave's battery
A standing POI whose data names a radio with a battery (the radio cave: the truck battery `wreck_battery`, `docs/ITEMS.md` "Car battery") SHALL have that battery laid as a heavy find when the island is furnished: by the island's heavy-finds keeper, after its rolled finds and before the raft's cargo, the same on every peer with nothing sent, and without changing the island generator, its rolls or the island's hash. It lies on the cell nearest the POI's cell at the radio's battery distance (2 tiles, counted as the larger of the two axes; when no cell at that distance qualifies, the next distance out, up to 3 more): a land cell reachable on foot from the first landing cell that holds nothing else that stands on the island; ties go to the cell nearest in a straight line, then to the first in reading order. An island with no such cell gets no battery. It is a heavy find in every way (heavy-finds "Heavy loads" and "Delivering a heavy find"): one player drags it at the find's slow pace, two walk it, and one left beside the raft rides to the next island. This adds to the rolled heavy finds, which still go to reefs only. Solo: the one offline player finds it and drags it alone.

#### Scenario: Solo, the battery in the cave
- **GIVEN** a 1-player run, offline, landed on island 4 `rock_colony` (either look)
- **WHEN** the island is furnished
- **THEN** one truck battery lies 2 tiles from the radio cave's cell on a cell the player can walk to, and no message was sent

#### Scenario: The same battery everywhere
- **GIVEN** the same rocky key furnished twice from the same layout
- **WHEN** the battery's cell is worked out
- **THEN** both times give the same cell, and an island without the radio cave gets no battery

### Requirement: El Loco's radio
On every rocky key, in both its looks, El Loco's radio SHALL stand at the radio cave's cell (the cave mouth) as a fitting. It is powered while a battery (the radio's battery item, `wreck_battery`) lies within 1.5 tiles of it, set down or carried there; carried away, it goes dead again. A player who can act (alive, on their feet, nobody's captive, on the island) MAY hold interact 3 s at the radio to tune it, except while the Miami contest is on the air (island-generation "The radio contest at El Loco's cave"), when tuning is not offered. On the hold's end the host SHALL decide, in this order:

- not powered: the tuner reads that the radio has no power and that the battery is right there in the cave; nothing else changes;
- it caught a broadcast less than an hour of clock ago (30 s): the tuner reads that it is only static and catches something every hour or so;
- every broadcast was heard this stay: the tuner reads that it catches nothing more;
- otherwise it catches the next broadcast: the first not yet heard this stay, counting on from the broadcast the run seed starts at (the run seed modulo the number of broadcasts; run seed 0 starts at the first). Every player on the island within 8 tiles of the radio reads it on their note label (its station, then its words) and hears the tuning sound; a player who hears the radio for the first time in the stay gains 10 Ánimo (npcs-dialogue "Found texts"). The next broadcast waits an hour of clock.

The first moment in a stay that a battery powers the radio, every player within 8 tiles reads El Loco's quip that he was never crazy, only out of battery; it is said once a stay. The radio lays nothing, moves nothing of the island's and calls no patrol. Solo: the one offline player drags the battery, tunes the radio, hears every broadcast and gains the Ánimo alone.

#### Scenario: Solo, no power
- **GIVEN** one offline player at the radio on a rocky key, the battery where it lies
- **WHEN** they hold interact 3 s
- **THEN** they read that the radio has no power and the battery is in the cave, and no broadcast plays

#### Scenario: Solo, the battery brought
- **GIVEN** the same player with Ánimo 50 who dragged the battery beside the radio, on run seed 2
- **WHEN** the battery is set down and they hold interact 3 s
- **THEN** they read El Loco's quip once, then the third broadcast (the fishing report), and their Ánimo is 60

#### Scenario: Only static for an hour
- **GIVEN** the same player right after that broadcast
- **WHEN** they tune again at once, and again 30 s later
- **THEN** the first tune reads that it is only static and plays nothing; the second plays the fourth broadcast, and their Ánimo stays 60

#### Scenario: Nothing left
- **GIVEN** a radio that played all four broadcasts this stay
- **WHEN** a player tunes it an hour later
- **THEN** they read that it catches nothing more

#### Scenario: Too far to hear
- **GIVEN** a party of two, one at the radio and one 12 tiles away
- **WHEN** the one at the radio tunes in a broadcast
- **THEN** only the one at the radio reads it and gains the Ánimo

#### Scenario: The contest's hours
- **GIVEN** the radio powered while the Miami contest is on the air
- **WHEN** a player stands at the radio
- **THEN** tuning is not offered, and it is again once the show is over
