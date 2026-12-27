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

## MODIFIED Requirements

### Requirement: Taken home from the last crossing
On the summary of a run that a cutter ended (`devuelto`), the row of this peer's living player SHALL say how that could have been met with, as a death's row does ("What to do next time"): after "Pa' que no te pase otra vez: ", or, when their run before this one ended the same way, after "Otra vez la misma piedra. A ver si con esto: " for a tip they have not read in an earlier run and "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: " for one they have; the first tip of the state `devuelto` of `death_tips.tres` they have not read, and once all were read the one read longest ago. The row still has no line about arriving. No other row says it.

#### Scenario: Solo, taken home three times
- **GIVEN** a 1-player offline profile and two tips for being taken home
- **WHEN** three runs in a row end that way
- **THEN** the first says to tie down, the second to paddle out of the light at once, and the third to tie down again
- **AND** the second opens with "Otra vez la misma piedra. A ver si con esto: ", and the third with "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: "

#### Scenario: Solo, arrived
- **GIVEN** a 1-player offline run
- **WHEN** its player lands
- **THEN** their row has no tip
