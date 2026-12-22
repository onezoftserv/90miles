## MODIFIED Requirements

### Requirement: Practice feedback
The player who gains a level SHALL read one line on the HUD's notice row for 5 s, on their own peer only: "Le vas cogiendo la vuelta: <skill> <level>", or at their last level "Ya eres un bárbaro: <skill> <level>", with the skill in standard menu Spanish, and after it what the levels give now, worked out from the numbers the game uses: how much faster they fish or work, how much more their remedies heal, that falling overboard tires them less, or, from the level that holds the course, that the Gulf Stream no longer pushes them off it. It SHALL fit the notice's two rows at both letter sizes in both languages. A starting level and the state a joiner receives show no line. The run menu SHALL show one row with the local player's four levels, at most 240 px wide. Solo: the same.

#### Scenario: Solo, the line and the row
- **GIVEN** one offline Pescador who reaches Construcción 1
- **WHEN** the HUD is read and the run menu opened
- **THEN** the notice row reads "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido." and the menu's row "Pes 1 · Con 1 · Med 0 · Nav 0"

#### Scenario: Somebody else's level
- **GIVEN** a host and a client
- **WHEN** the host's player gains a level
- **THEN** the client's notice row shows no line for it

#### Scenario: Navigation holds the course
- **GIVEN** one offline player with Navegación 1
- **WHEN** they reach Navegación 2
- **THEN** the notice says the Gulf Stream no longer pushes them off course
