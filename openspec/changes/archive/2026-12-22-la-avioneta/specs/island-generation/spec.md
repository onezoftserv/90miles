## ADDED Requirements

### Requirement: The patrol plane
On an on-graph island of the mid or far band, from island 3, where the `patrol_plane` set piece's own roll holds (data: one stay in five; never at run seed 0), a patrol plane SHALL fly over once a run, by day, no sooner than its moment after the landing, while a player is on the island and the weather neither keeps patrols in port nor blinds sight. It SHALL look with two straight passes, each over a player out on the island, the first heard before it moves in.

#### Scenario: Solo, seen in the open
- **GIVEN** one offline player standing in the open on a far island by day
- **WHEN** the plane passes over them
- **THEN** it has seen them on its first pass, the run flag `avioneta_aviso` is set, and they read that a box is coming and the American cutter will look for them

#### Scenario: Solo, hidden
- **GIVEN** one offline player under a roof with no fire lit
- **WHEN** the plane has flown its two passes
- **THEN** it goes with no box and no flag, and the player reads that it saw nobody

#### Scenario: Not at night, nor in a squall
- **GIVEN** the plane's moment come at night, or in a squall
- **WHEN** the day, or a clear sky, comes back
- **THEN** it flies then and not before

### Requirement: What the plane sees
The plane SHALL see a player who is out on the island, not hidden and under no shelter, or a lit fire, that stays within its sight of the point under it for its spot time (data). It SHALL see the party at most once.

#### Scenario: The fire gives them away
- **GIVEN** one offline player crouched in the scrub beside a lit fire
- **WHEN** the plane passes over
- **THEN** it has seen the party

### Requirement: The box
After it has seen the party, the plane's next pass SHALL drop a box by parachute on the nearest cell to them that a player can walk to, and the host SHALL lay what it held there as pick-ups: water pouches and rations, more for each extra player (data).

#### Scenario: Solo, the box lands beside them
- **GIVEN** one offline player the plane has seen
- **WHEN** its drop has come down
- **THEN** three water pouches and two rations lie on land within a few tiles of where they stood
