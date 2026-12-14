## ADDED Requirements

### Requirement: Telling the hurricane
On the storm key each peer's HUD SHALL tell the hurricane from the synced weather: while it is warned the weather window reads "Ciclón" with the time left before it comes in (minutes and seconds), and while it blows "Ciclón" with a boss bar of the time it has left; this peer's own player says a line in a bubble only this peer sees when the hurricane is warned (on landing), when it comes in and when it passes (or, with no standing player of its own, the notice row shows the line's short hint). A refused launch shows the rough-sea line. Drawing only: nothing is sent for it. With exactly 1 player, offline, the lone player's HUD tells the same.

#### Scenario: Solo reads the countdown
- **GIVEN** one offline player 30 s after landing on the storm key
- **WHEN** the HUD is drawn
- **THEN** the weather window reads "Ciclón 2:00" and the player said the warning line once

#### Scenario: The storm's bar
- **GIVEN** one offline player 60 s into the hurricane
- **WHEN** the HUD is drawn
- **THEN** a boss bar named "El ciclón" stands three quarters full

### Requirement: The hurricane in the album and the libreta
The hurricane (`el_ciclon`) SHALL be a kind of the album and of the apuntes like every creature, though it has no body to stand within sight: this peer's player sees it the first time ever it blows on the island they stand on (the album keeps it and the player says its sight line once, as for any kind), and watches it, for the apuntes table's seconds unbroken, standing still or crouched on a sheltered cell (a roofed cell or a pit not under water) while it blows; its entry is then written in the libreta. A warning is not the hurricane, and out in the open it is not watched. Local only, as the album and the apuntes are: nothing is sent. With exactly 1 player, offline, the lone player sees it and writes it the same way.

#### Scenario: Solo sees it blow and writes it from the roof
- **GIVEN** one offline player on the storm key who has never seen the hurricane
- **WHEN** the hurricane is warned, then comes in, and the player stands in the open for 12 s, then still under the family's roof for 10 s
- **THEN** the album keeps it only once it blows, the sight line is said once, nothing is written from the open and its libreta entry is written from the roof
