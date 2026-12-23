## ADDED Requirements

### Requirement: A tool's words say what it does
The words the tuning has for a capability SHALL be true of the simulation in both languages and SHALL read as a sentence wherever they are shown: the card's "Sirve pa' ...", a use's and a recipe's "con qué ..." and a refusal's "Te falta con qué ...". The compass and the charts SHALL each say that they hold the course with the other. What only a knife does SHALL name the knife ("cortar a cuchillo", "do knife work"). The sunglasses SHALL promise the glare and nothing against Calor. A refusal SHALL fit the notice's two rows. Solo the same.

#### Scenario: Solo, a compass alone
- **GIVEN** one offline Pescador at sea on the raft with only a compass, then only the charts, then both
- **WHEN** the current pushes
- **THEN** only with both does the raft hold its course, and the compass's card reads "saber dónde queda el Norte (con las cartas, aguantas el rumbo)"

#### Scenario: Solo, a tire with no knife
- **GIVEN** one offline player with a tire in hand, rope and no knife
- **WHEN** they use the tire
- **THEN** the line reads "Te falta con qué cortar a cuchillo."
