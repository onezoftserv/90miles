## MODIFIED Requirements

### Requirement: Who is who
"Lo visto" SHALL list everybody whom "NPC memory" remembers a player by and who may wait on some cay of the journey, in the order a run may bring them, and after them whoever waits on none, only once met.
- **Met in some earlier run:** the name, who they are (`NpcData.description_es/en`), and in how many runs they and this player have met. If they have landed in any of this player's runs, it SHALL say in how many, as something of theirs: the count is the party's, so it goes up for a player who died before the shore and for one who never talked to them.
- **Not met:** never the name. It SHALL say on which cay there may be somebody who is missing from the list and around which mile: the first of that person's cays that the player has seen, or, with none seen, the mile of the first of all. After that comes the clue that person's file gives (`unmet_hint_es/en`): what to look or listen for.

The cays SHALL be worked out from the same spawn rules that stand people on an island, a variant that leaves somebody out included, so somebody new is on the list with no script change. Who they are SHALL hold for whoever met them once, on any of their cays and in any run, and SHALL NOT tell what they keep for whoever earns it. Everybody who waits on a cay SHALL have a clue in both languages, true at any hour and on each of their cays. Nobody is met on the page: it reads the profile and changes nothing. The profile counts a run once it is over, so of what is missing the page SHALL say that it is missing from the list, never that the player does not know it or has not seen it: in a run put away for another day they may have. The same with exactly 1 player, offline; in co-op each player reads their own.

#### Scenario: Solo, somebody met
- **GIVEN** exactly one player offline who met El Loco in two runs
- **WHEN** they read his row
- **THEN** it says who he is, and "Se han visto en 2 travesías."

#### Scenario: Solo, somebody who landed too
- **GIVEN** exactly one player offline who met Papo once and landed with him
- **WHEN** they read his row
- **THEN** it ends "Se han visto en una travesía. Ya llegó a la Florida una vez."

#### Scenario: Solo, somebody not met on a cay the player knows
- **GIVEN** exactly one player offline who has been on the rocky cay and on no reef, and never met Yusnavy
- **WHEN** they read his row, "¿?"
- **THEN** it says "En el cayo de piedra, por la milla 20, puede haber alguien que falta en esta lista. Si oyes cantar un strike y no hay estadio, agacha la cabeza: lo que viene es una piedra."

#### Scenario: Solo, somebody on a cay not seen
- **GIVEN** the same player, who never saw the storm cay
- **WHEN** they read Rosita's row
- **THEN** it says "En un cayo que falta en esta lista, por la milla 52, puede haber alguien que falta también.", and her clue

#### Scenario: The captain
- **GIVEN** a player who was never questioned by Captain Rodríguez
- **WHEN** the page opens
- **THEN** no row and no total speaks of him; once he has questioned them, he is the last row

#### Scenario: Solo, a run put away
- **GIVEN** exactly one player offline who met Ramón on the coast cay in their first run and left the run for another day
- **WHEN** they read his row from the title
- **THEN** it is still "¿?", and what it says holds: somebody is missing from this list, on a cay that is missing too

#### Scenario: Nobody is looked for where they never stand
- **GIVEN** a player who has seen the rocky cay and not the coast cay, and never met Yunior
- **WHEN** they read his row
- **THEN** it does not name the rocky cay, where he has no ground to stand on
