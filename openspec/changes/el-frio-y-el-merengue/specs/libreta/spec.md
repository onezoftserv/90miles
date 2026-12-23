## MODIFIED Requirements

### Requirement: The big thing in the libreta
The libreta of each living player SHALL gain one extra line (`lines.md`), shown on the card and kept as every line about somebody met, each once a run. On landing, after the island's own, whoever rode a crossing with Felo's thing aboard has one line for what became of it, the last that holds: it came along; the cutter took them for a yacht; a squall filled the fridge; the cutter stopped for the toilet; it was lost. On landing on island 2, whoever talked to Felo in this run and came by a crossing of which no raft had it has a line for having left it with him. Whoever gives it to Ramón has a line there and then. These stand in the place of the line of "The NPC in the libreta", which Felo has not. What became of it at sea SHALL go with the crossing's result, so a run put down on the island and gone on with still writes its line. With exactly 1 player, offline, the same.

#### Scenario: Solo, no head for business
- **GIVEN** one offline player who talked to Felo on a sandbar with the toilet
- **WHEN** they leave without it and land on island 2
- **THEN** the card shows, after the island's own, "Dejé la taza de baño en la playa con Felo. Yo no tengo visión de negocio."

#### Scenario: Solo, sailed and lost
- **GIVEN** one offline player who sailed from island 1 with the bike and lost it in a swell
- **WHEN** they land on island 2
- **THEN** the card shows "El mar se llevó la bicicleta sin ruedas. Si aparece en otra playa, no fui yo.", and not the line about bringing it

#### Scenario: A friend who was not there
- **GIVEN** a client who joined on island 2, after the crossing where the cutter stopped for the toilet
- **WHEN** the libreta's lines are written there
- **THEN** that client's says nothing of the toilet

#### Scenario: Solo, never near him
- **GIVEN** one offline player who never talked to Felo and leaves island 1 without his thing
- **WHEN** they land on island 2
- **THEN** no line speaks of him

#### Scenario: Solo, something in the fridge
- **GIVEN** one offline player whose fridge a squall filled on the crossing to island 4
- **WHEN** they land there
- **THEN** the card shows "El refrigerador dio agua en la turbonada. Al tiempo, pero más de la que da la pila de mi casa.", and not the line about bringing it
