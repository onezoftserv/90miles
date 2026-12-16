## ADDED Requirements

### Requirement: The tour boat's cooler
On the mangrove key's standard look, the sunk tour boat (`lancha_turistica`) SHALL lay one empty cooler (`nevera`) within 3 cells of its anchor. This is the cooler that `docs/ISLANDS.md` §3's tourist boat wreck lists as sealed storage.

- The cooler's row is laid after the starters and after the rows laid last on the shared dice, on dice of its own (content-data "A loot row laid last on its own dice"). Every starter, every other point and every other pick-up of the island, the hideout's stash among them, stand where they would stand without it.
- The river mouth look's passenger launch lays no cooler.
- Like the boat's other finds, the cooler is there once and does not come back after it is taken.

Solo: the same island for one player.

#### Scenario: Every maze key has its cooler
- **GIVEN** island 3 of `mangrove_maze` in its standard look, generated for a 1-player run, for each of run seeds 1 to 40
- **WHEN** its pick-ups are read
- **THEN** exactly one empty cooler lies within 3 cells of the tour boat's anchor

#### Scenario: The cooler moves nothing
- **GIVEN** island 3 of `mangrove_maze` in its standard look, for each of run seeds 1 to 40
- **WHEN** it is generated with the cooler's row and again without it
- **THEN** the skiff's starter, every point and every other pick-up, the hideout's stash among them, stand in the same cells

#### Scenario: None at the river mouth
- **GIVEN** island 3 of `mangrove_maze` in its river mouth look, for each of run seeds 1 to 10
- **WHEN** its pick-ups are read
- **THEN** no cooler lies on it
