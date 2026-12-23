## MODIFIED Requirements

### Requirement: Placing a build site
When a player places a build-site recipe at a workbench in their reach, the host SHALL put an empty site of that recipe on the free cell nearest the player within 1 tile whose terrain the recipe allows (any land when it lists none): not the bench's cell and not one holding a structure or a site. The cells the bench's picture hides (beside it, behind it and the corners behind) SHALL be taken only when no other cell within 2 tiles is free. An island holds at most one unfinished site per recipe; a second request, or one with no free cell, changes nothing. A solo player places and builds sites alone.

#### Scenario: One unfinished fire
- **GIVEN** one offline player who placed a fire site and has not built it
- **WHEN** they ask the bench for a fire site again
- **THEN** no second site appears, and once the first fire is built they may place another

#### Scenario: A client's request names only the recipe and the bench
- **GIVEN** a client within 1 tile of the workbench
- **WHEN** it asks for a rain catcher site
- **THEN** the host places the site by the client's own player, at a cell the host picks; the request carries no position

#### Scenario: Solo, ordered from behind the bench
- **GIVEN** one offline player standing right behind the workbench
- **WHEN** they choose the fire
- **THEN** its site lies on a cell the bench does not hide

## ADDED Requirements

### Requirement: Bench work chosen again
Choosing at the same workbench the recipe already under way there SHALL change nothing: the work goes on from where it was. Another recipe, or another bench, starts anew. Exactly 1 player, offline, the same.

#### Scenario: Solo, pressed twice
- **GIVEN** one offline player halfway through twisting a rope
- **WHEN** they choose it again at that bench
- **THEN** half of it is still done

### Requirement: The bench answers along its width
A workbench SHALL be within reach from any spot of its drawn width, 16 px to each side of its middle, for its list, its work and its sites alike. Exactly 1 player, offline, the same.

#### Scenario: Solo, at the end of the table
- **GIVEN** one offline player a tile and a half from the end of the table, farther than that from its middle
- **WHEN** they look at the prompt
- **THEN** it offers the bench
