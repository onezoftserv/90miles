## ADDED Requirements

### Requirement: Standing still on purpose
The time that a teammate does nothing at all ("Teammate state word", "En la luna") SHALL NOT run while standing still is what they are there to do: under a roof or in a dry pit while the island's hurricane blows, on watch at the bow of a crossing, or crouched out of the guards' sight. It SHALL run for whoever stands still anywhere else, out in the hurricane included. With exactly 1 player there are no rows, and the run is the same.

#### Scenario: Two friends wait out the hurricane
- **GIVEN** a host and a client under the family's roof while the hurricane blows
- **WHEN** neither touches a key for the four minutes that it lasts
- **THEN** neither row reads "En la luna"

#### Scenario: The lookout's whole crossing
- **GIVEN** two riders, one of them standing on the mark at the bow
- **WHEN** they stand watch for 100 s without moving
- **THEN** their row reads nothing, and that of a rider who sat idle as long reads "En la luna"

#### Scenario: Solo, the same storm
- **GIVEN** one offline player under the family's roof
- **WHEN** the hurricane blows
- **THEN** there is no row and no state word anywhere
