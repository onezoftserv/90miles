## ADDED Requirements

### Requirement: Who is who
"Lo visto" SHALL list everybody whom "NPC memory" remembers a player by and who may wait on some cay of the journey, in the order a run may bring them, and after them whoever waits on none, only once met.
- **Met in some earlier run:** the name, who they are (`NpcData.description_es/en`), and in how many runs they and this player have met. If any of those runs landed with them aboard, it SHALL say in how many.
- **Not met:** never the name. It SHALL say on which cay there may be somebody the player does not know and around which mile: the first of that person's cays that the player has seen, or, with none seen, the mile of the first of all. After that comes the clue that person's file gives (`unmet_hint_es/en`): what to look or listen for.

The cays SHALL be worked out from the same spawn rules that stand people on an island, a variant that leaves somebody out included, so somebody new is on the list with no script change. Who they are SHALL hold for whoever met them once, on any of their cays and in any run, and SHALL NOT tell what they keep for whoever earns it. Everybody who waits on a cay SHALL have a clue in both languages, true at any hour and on each of their cays. Nobody is met on the page: it reads the profile and changes nothing. The same with exactly 1 player, offline; in co-op each player reads their own.

#### Scenario: Solo, somebody met
- **GIVEN** exactly one player offline who met El Loco in two runs
- **WHEN** they read his row
- **THEN** it says who he is, and "Se han visto en 2 travesías."

#### Scenario: Solo, somebody who landed too
- **GIVEN** exactly one player offline who met Papo once and landed with him
- **WHEN** they read his row
- **THEN** it ends "Se han visto en una travesía. Y contigo llegó una vez."

#### Scenario: Solo, somebody not met on a cay the player knows
- **GIVEN** exactly one player offline who has been on the rocky cay and on no reef, and never met Yusnavy
- **WHEN** they read his row, "¿?"
- **THEN** it says "En el cayo de piedra, por la milla 20, puede haber alguien que no conoces. Si oyes cantar un strike y no hay estadio, agacha la cabeza: lo que viene es una piedra."

#### Scenario: Solo, somebody on a cay not seen
- **GIVEN** the same player, who never saw the storm cay
- **WHEN** they read Rosita's row
- **THEN** it says "Alguien que no conoces puede estar en un cayo que todavía no has visto, por la milla 52.", and her clue

#### Scenario: The captain
- **GIVEN** a player who was never questioned by Captain Rodríguez
- **WHEN** the page opens
- **THEN** no row and no total speaks of him; once he has questioned them, he is the last row
