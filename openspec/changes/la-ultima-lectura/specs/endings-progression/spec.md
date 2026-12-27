## ADDED Requirements

### Requirement: The other face of a cay
A cay with several faces is called by one name at the forks and by the arrow. When a run first stands on its plain face and the player's profile already counts another of its faces, the summary SHALL name it "<name> (el otro)" ("<name> (the other one)"), so that it does not call new a place that the game itself named to them before. A face with a name of its own keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, the storm key after the hotel
- **GIVEN** exactly one player offline who slept in the half-built hotel in an earlier run, on what the arrow called the storm key
- **WHEN** a run in which they first stood on the plain storm key ends
- **THEN** the prize names "el cayo de la tormenta (el otro)"

#### Scenario: Solo, the first of them
- **GIVEN** exactly one player offline who has seen no face of the storm key
- **WHEN** a run in which they stood on the plain one ends
- **THEN** the prize names "el cayo de la tormenta"

### Requirement: What a run leaves is not called all of it
The summary SHALL name the skill levels that the next run starts with as part of what was learned, never as all of it, since they stop short of the last level a run can reach. When the run raised one of them it SHALL name every level that the next run starts with, those raised by earlier runs too, so that no skill seems to be lost; when it raised none it says nothing of them.

#### Scenario: Solo, a run that reached the last level
- **GIVEN** exactly one player offline who read "Ya eres un bárbaro: Pesca 3" in the run
- **WHEN** the run ends and Pesca 2 stays for the next one
- **THEN** the summary says "De lo aprendido, te llevas: Pesca 2."

#### Scenario: Solo, one raised and one from before
- **GIVEN** exactly one player offline who began the run with Medicina 1 and gained Pesca 2 in it
- **WHEN** the summary shows
- **THEN** it names Pesca and Medicina as what the next run starts with
