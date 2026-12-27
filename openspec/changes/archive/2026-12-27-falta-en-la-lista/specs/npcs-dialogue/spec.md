## MODIFIED Requirements

### Requirement: Yunior hides on a cay
Yunior (`resources/npcs/yunior.tres`, age 12) SHALL stand alone on the island of 2 to 5 that his own roll picks (chance 0.4), on a scrub or dune cell a player can walk to from the landing, at most once a run. His rule names the cays that have such ground (the coast cay, the reef cay, the lighthouse cay, the storm cay and the shipwreck reef); where the run deals another one at his island he stands nowhere in that run. His lines, rule, needs, fear and ending roles SHALL be data (`resources/npcs/yunior.tres`, `dialogue/yunior_*.tres`), and his NPC SHALL name *El Niño* as its arrival ending.

#### Scenario: Found hiding
- **GIVEN** one offline player on the island Yunior's roll picked, one of the cays that his rule names
- **WHEN** the island loads
- **THEN** Yunior stands on a scrub or dune cell of it, and on no other island of the run

#### Scenario: No ground for him
- **GIVEN** a solo run, offline, that deals the rocky key at the island Yunior's roll picked
- **WHEN** that island and those after it load
- **THEN** he stands on none of them, and "Lo visto" sends nobody to look for him there
