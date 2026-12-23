## ADDED Requirements

### Requirement: The party box
The game SHALL ship the *Cajita de fiesta* (`cajita`), a food that stacks to 4, weighs 0.4 and is never spawned by tag: it is only given ("The passenger pays" of `npcs-dialogue`). Eating it SHALL take 2 s and give 12 Hambre, 5 less Sed and 10 Ánimo, the Ánimo at most once a day per player. It keeps as cooked food does and cannot be cooked or cut. Its words are in `lines.md`. The same with one player offline.

#### Scenario: Solo, everything in one compartment
- **GIVEN** one offline player at hunger 40, thirst 40 and morale 40 with two boxes
- **WHEN** they eat both on the same day
- **THEN** each gives 12 of hunger and takes 5 of thirst, the first gives 10 of morale and the second none

#### Scenario: Solo, it is nowhere on the sand
- **GIVEN** 200 run numbers and one offline player
- **WHEN** every island of each is built
- **THEN** no box lies on any of them
