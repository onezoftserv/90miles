## ADDED Requirements

### Requirement: One tin a party
In a party there SHALL be one tin, the host's: what waits in it is in the host's profile alone, and a guest's own waits for a normal run they play alone or host. The host SHALL decide where it stands, what fits and whether it was swapped, and tell every peer the cell, the look and, once there is one, the note on the sign; a joiner is told as they come in. Anybody who is alive, standing and in reach may put something of theirs in; only the host may take out what is there, that same day or on another trip. A guest's prompt SHALL say for whose next trip it is before they press, and a guest who presses at a closed tin is told whose it is. When a guest leaves something the host's row SHALL say who and what. Which kind of island it waits on SHALL travel as one of the run's flags, never what it holds. A host who leaves, or a run that is put away, changes nothing of it. With exactly 1 player, offline, that player is the host.

#### Scenario: A guest leaves something
- **GIVEN** a host named Yeni and a guest with a compass in hand beside the empty tin
- **WHEN** the guest looks at it and presses
- **THEN** the prompt read "Dejar pa'l próximo viaje de Yeni: Brújula", the compass leaves the guest's bag, both screens show the tin closed, and only the host's profile keeps it

#### Scenario: A guest at the host's
- **GIVEN** a host named Yeni whose tin waits on this island, swapped, and a guest who gets there first
- **WHEN** the guest presses, and then Yeni does
- **THEN** the guest's row says that what is in there is Yeni's and nothing moves; Yeni has the thing and reads the note, and the sign has the note on both screens

#### Scenario: A present
- **GIVEN** a host named Yeni and a guest named Papito, beside the empty tin
- **WHEN** Papito leaves a compass in it
- **THEN** Yeni's row says "Papito te dejó esto en la lata: Brújula.", and a press of Yeni's takes it out

#### Scenario: Two press at once
- **GIVEN** a host and a guest, each with a thing that fits, who press beside the empty tin in the same moment
- **WHEN** the host hears both
- **THEN** one thing goes in, the other press finds a tin that answers nobody for a second, its owner keeps their thing, and both see the same tin

#### Scenario: Somebody comes in late
- **GIVEN** a party on island 4 with something waiting on this island's kind
- **WHEN** a player joins
- **THEN** they see the sign and the closed tin on the same cell

#### Scenario: Solo, the guest's own
- **GIVEN** a player whose own tin has something in it, who has just played a run as a guest
- **WHEN** they start a normal run alone
- **THEN** it still waits, and the forks say so
