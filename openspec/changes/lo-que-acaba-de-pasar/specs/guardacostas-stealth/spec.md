## ADDED Requirements

### Requirement: The same cause is called once
When a boat of the island has called out over its loudhailer a noise, a smoke or somebody in the water, no boat of the island SHALL call that same cause out again for 60 s: its light turns and it searches as before, and says nothing. An alert that nobody announced SHALL end with nothing said either. A boat SHALL NOT call that all is quiet while another boat of the island has its people ashore, rowing in or out, nor over a call of its own that has not been up for its reading time. A boat that passes by keeps its report, and one that leaves with somebody aboard calls that always. Words only. Solo the same.

#### Scenario: Solo, chopping wood
- **GIVEN** exactly one player, offline, whose axe a boat hears three times in a minute
- **WHEN** its light turns to them each time
- **THEN** the loudhailer names the noise once

#### Scenario: Solo, one swimmer and two boats
- **GIVEN** exactly one player, offline, swimming in sight of two boats
- **WHEN** both raise the alert in the same second
- **THEN** both lights turn to them, one boat calls it out, and the other says nothing, neither then nor when its alert ends

#### Scenario: Solo, an alert that ends at once
- **GIVEN** exactly one player, offline, reading a boat's call about a smoke
- **WHEN** that boat's alert ends before the call has been up for its reading time
- **THEN** the call stays up and nothing says that the sector is clear

#### Scenario: Solo, a boat goes and a squad stays
- **GIVEN** exactly one player, offline, with two boats, one of them with its squad ashore
- **WHEN** the other's alert ends
- **THEN** nothing says that the sector is clear

### Requirement: Only whoever is seen is spotted
A player SHALL be spotted only in a step in which something of the guard sees them and they are not hidden. When their time to be spotted gets shorter (they walk away from a companion who hides well) with the meter already past it, the meter SHALL go on draining and nobody is spotted until they are seen again. Solo the same.

#### Scenario: Solo, away from El Chino
- **GIVEN** exactly one player, offline, with the spot meter at 3 s beside El Chino, who makes the time longer
- **WHEN** they walk away from him in the dark
- **THEN** nobody spots them, and the meter goes down
