## MODIFIED Requirements

### Requirement: Run summary totals
The run summary SHALL show islands reached (the islands the party stood on this run, the sandbar being 1), days survived (the day the clock showed when the run ended, starting at 1) and how long the run lasted. Companions saved and lost show only while either is above 0, and texts found only while above 0; until npcs-dialogue adds companions and found texts, neither line shows. A joiner shows the host's island count. 1 player and co-op show the same totals.

#### Scenario: A first day on the sandbar
- **GIVEN** a 1-player run that ends on the sandbar on day 1 after 3 minutes
- **WHEN** the summary shows
- **THEN** it reads "Islas: 1", "Días: 1" and a length of 3:00, and shows no "Compañeros" or "Textos" line

#### Scenario: After the coast cay
- **GIVEN** a 1-player run that reached the coast cay and ends on day 2
- **WHEN** the summary shows
- **THEN** it reads "Islas: 2" and "Días: 2"

#### Scenario: A joiner on the coast cay
- **GIVEN** a host on the coast cay
- **WHEN** a client joins
- **THEN** the client counts 2 islands reached

#### Scenario: Companions to count
- **GIVEN** a 1-player summary with 1 companion saved and none lost
- **WHEN** it shows
- **THEN** it reads "Compañeros: 1 a salvo, 0 sin llegar" and shows no "Textos" line

### Requirement: Practice feedback
The player who gains a level SHALL read one line on the HUD's notice row for 5 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres {un bárbaro|una bárbara}: <skill> <level>" (la-ultima-lectura: what a run carries over stops short of that level, so many a run reads it again, each time in the next of its two ways or more), with the skill in standard menu Spanish, and after it what the levels give now, worked out from the numbers the game uses: how much faster they fish or work, how much more their remedies heal, that falling overboard tires them less, or, on the rise that reaches the level that holds the course (a lesson may lift past it), for whoever does not hold it by their trade already, that the Gulf Stream no longer pushes them off it; the levels after it say what they give, as the others. It SHALL fit the notice's two rows at both letter sizes in both languages. A level comes in the middle of a mend or a landing: a line that the row dropped before it was read SHALL be said again, whole, as soon as the row is free and the player has nothing else to read (la-ultima-lectura). A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido." and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Solo, a danger over the line
- **GIVEN** one offline player a second into the line of a new level
- **WHEN** a danger takes the row for 4 s
- **THEN** the level's line comes back whole after it, once

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it

#### Scenario: Navigation holds the course
- **GIVEN** one offline Pescador with Navegación 1
- **WHEN** they reach Navegación 2
- **THEN** the notice says the Gulf Stream no longer pushes them off course

#### Scenario: Solo, the level after it
- **GIVEN** one offline player with Navegación 2
- **WHEN** they reach Navegación 3
- **THEN** the notice says that falling overboard tires them less, and nothing about the Gulf Stream

#### Scenario: Solo, a lesson that jumps
- **GIVEN** one offline Pescador with Navegación 1
- **WHEN** a lesson takes them to Navegación 3
- **THEN** the notice says the Gulf Stream no longer pushes them off course
