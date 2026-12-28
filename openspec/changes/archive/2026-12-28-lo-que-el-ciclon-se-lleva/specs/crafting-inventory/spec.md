## MODIFIED Requirements

### Requirement: Placing a build site
When a player places a build-site recipe at a workbench in their reach, the host SHALL put an empty site of that recipe on the free cell nearest the player within 1 tile whose terrain the recipe allows (any land when it lists none): not the bench's cell and not one holding a structure or a site. The cells the bench's picture hides (beside it, behind it and the corners behind), those on or behind the picture of a sign, a palm, a building or a piece of scenery that stands, and those right behind or right before something built or being built SHALL be taken only when no other cell within 2 tiles is free. An island holds at most one unfinished site per recipe; a second request, or one with no free cell, changes nothing. A solo player places and builds sites alone.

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

#### Scenario: Solo, the first fire on the first cay
- **GIVEN** one offline player on either shape of the first cay, standing between the workbench and the sign south of it
- **WHEN** they choose the fire
- **THEN** its site lies beside that cell and not on it, and neither the site nor the fire is behind the sign or over it

#### Scenario: Solo at the rental shack
- **GIVEN** one offline player anywhere in reach of the bench in the rental shack
- **WHEN** they choose the fire
- **THEN** its site lies outside the shack's picture
