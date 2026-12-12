# Spec Delta

## ADDED Requirements

### Requirement: Doctor Alfredo on the rocks
Doctor Alfredo SHALL stand on island 5 or 6, a reef cay, when the companion lot picks him (chance 0.2), on the free rock cell nearest the landing that a player can walk to, at most once a run. The first talk SHALL play his greeting and joining lines and he SHALL join the party. He SHALL not run. His lines, rule, skills, need and ending roles SHALL be data (`npcs/alfredo.tres`, `dialogue/alfredo_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on his reef cay in a run whose lot picked him
- **WHEN** they talk to the old man on the rocks
- **THEN** they hear his greeting and his warning about his heart, and he walks after them

### Requirement: The médico
A night's rest beside Doctor Alfredo SHALL heal 60 health, twice Dayana's. While a living companion with IDENTIFY_PLANTS stands within its skill range of a player, that player's item card SHALL show an unknown plant's notes and drop its unknown note, on every peer, read from the synced bodies.

#### Scenario: The manzanillo
- **GIVEN** one offline player holding a manzanillo
- **WHEN** they read its card beside the doctor, and then twenty tiles from him
- **THEN** the first card says what it is and the second does not

### Requirement: The daily pill
A companion with a daily item SHALL carry a count of it (`doses` in the state contract: an int; absent means none), synced to every peer; Doctor Alfredo SHALL join with 3 `pastillas_vencidas` and hold at most 7. At each dawn ashore with the party the host SHALL take one, or with none take 20 health; while it has none it SHALL not heal by itself and its badge SHALL say "Sin pastillas". A player holding the item SHALL hand one over through its talk point. Mirta and Tito SHALL sell the pills.

#### Scenario: Out of pills
- **GIVEN** one offline player with the doctor and no pills left
- **WHEN** dawn comes
- **THEN** he loses 20 health, says so, and his badge asks for pills

#### Scenario: The client hands them over
- **GIVEN** a host and a client, and the client's player holding expired pills beside the doctor
- **WHEN** they talk to him
- **THEN** the host takes one and every peer sees his count rise

### Requirement: No long swim
A companion SHALL refuse a swimmers' route whose swim (its shortest length at the crossing's scroll) is longer than its longest swim; Doctor Alfredo's is 20 tiles, so he refuses the binoculars swim and the dolphins.

#### Scenario: The binoculars swim
- **GIVEN** one offline player with the doctor beside them
- **WHEN** they launch the binoculars swim
- **THEN** the launch prompt named him, he calls out his refusal and he stays
