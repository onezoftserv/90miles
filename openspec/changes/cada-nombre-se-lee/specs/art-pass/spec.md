## ADDED Requirements

### Requirement: The cross of a companion's care stays at the shoulder
The green cross that goes up beside a player a companion looks after SHALL start at the shoulder of the player's figure and rise a pixel with each of its pictures. In every frame it SHALL stand where that puts it, beside the figure as it is drawn on that screen, and never at the feet in between.

#### Scenario: Solo, Dayana looks after them
- **GIVEN** one offline player with 60 health and Dayana beside them
- **WHEN** the cross goes up
- **THEN** in each frame it is at the shoulder or higher, and no frame shows it lower than the one before

#### Scenario: On a bad line
- **GIVEN** a client that draws a friend a few pixels from where the host has them
- **WHEN** a companion looks after that friend
- **THEN** the cross goes up beside the figure the client sees
