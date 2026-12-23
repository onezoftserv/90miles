## ADDED Requirements

### Requirement: A player on the ground is told what gets them up
While the local player is downed or in a last stand the objective row SHALL say so before any other goal, in the session's language, with the whole seconds left (a second begun counts), in the kit's yellow: with a teammate standing who could come, "En el suelo: pide agua · 72 s" ("You're down: ask for water · 72 s"); with nobody who could come and something in the bag that would stand the player up now, "En el suelo: tómate algo · 9 s" ("You're down: drink something · 9 s"); with nobody and nothing, "En el suelo y sin na' que tomar · 9 s" ("Down, with nothing to drink · 9 s"); on a crossing, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s" ("Out of strength: hold on till land · 60 s"). Something that would stand them up is an item whose reviving use the host would accept this moment, so a coconut counts only with a blade. The dead and captives read no such line. Every line fits the row. With exactly 1 player, offline, the lines are those of nobody who could come.

#### Scenario: Alone with water in the bag
- **GIVEN** a solo player, offline, on land on run 1 with driftwood and a rain cup in the bag
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo: tómate algo · 12 s" in yellow, and after they drink and stand it is the usual goal in its usual colour

#### Scenario: Alone with nothing
- **GIVEN** a solo player, offline, with only driftwood
- **WHEN** their health reaches 0
- **THEN** the row reads "En el suelo y sin na' que tomar · 12 s"

#### Scenario: A coconut and no blade
- **GIVEN** a solo player in a last stand with a coconut and nothing that opens it
- **THEN** the row says there is nothing to drink; with a knife in the bag too, it says to drink

#### Scenario: A friend stands
- **GIVEN** two players on an island, the local one downed and the other standing
- **THEN** the row reads "En el suelo: pide agua · 90 s"
