## MODIFIED Requirements

### Requirement: The objective follows the hurricane
While the storm key's hurricane is warned or blowing, the objective row of a player standing on the island SHALL read, in this order: a friend on the ground, when that comes first ("The goal while a friend is on the ground"); with the raft built and not tied, until 30 s before the storm, "Amarra la balsa ya"; from a minute before the storm until it passes, out in the open, "Busca techo al <rumbo>" with the way to the nearest roof or dry pit that the surge has not taken and will not take (the nearest of all when it takes every one; "Cava un hueco en la duna" where there is none), and on such a cell, or on any sheltered cell once the storm blows, "Aguanta aquí a que pase"; otherwise the usual goal, except that a raft ready to leave reads "Espera que pase el ciclón", because the sea is closed. Each within 27 glyphs. It reads only synced state. The same with exactly 1 player, offline.

#### Scenario: Solo, out in the open
- **GIVEN** a 1-player run on the storm key, offline, with the player on open scrub
- **WHEN** 45 s are left before the hurricane
- **THEN** the row reads "Busca techo al" and the way to the nearest roof, and "Aguanta aquí a que pase" once they are under it

#### Scenario: Solo, with a raft
- **GIVEN** a 1-player run on the storm key, offline, with the raft built and two minutes left
- **WHEN** the player has not tied it, and then ties it
- **THEN** the row reads "Amarra la balsa ya", then "Espera que pase el ciclón"

#### Scenario: Solo, a car and a shack by the water
- **GIVEN** a 1-player run at the half-built hotel, offline, with the player by the beached almendrón, and then in the rental shack that the surge reaches
- **WHEN** 30 s are left before the hurricane
- **THEN** both times the row reads "Busca techo al" and the way to a roof that stays dry

#### Scenario: Solo, already under a roof when it blows
- **GIVEN** the same player in the rental shack
- **WHEN** the hurricane blows
- **THEN** the row reads "Aguanta aquí a que pase"

### Requirement: When the raft-site arrow hides
The raft-site arrow SHALL be hidden while what it points at (the site, or the other way off the goal is about) is on screen, while the local player has left the island on a crossing, while the crafting list or a sign note is open, while a screen is over the run, while it would touch a window of the HUD, a speech bubble, whoever is speaking, or a call of the guard, and while the player waits for the hurricane to pass under cover or has only a pit to dig. While the goal is a roof against the hurricane and that roof is on screen, the arrow SHALL stand right above it and point down at it, by the same rules; where that place is behind the windows at the top, it says which way, as for a roof off the screen. With exactly 1 player, offline, the same holds.

#### Scenario: No arrow at sea
- **GIVEN** a solo player, offline, on a crossing
- **WHEN** the HUD is drawn
- **THEN** no raft-site arrow shows

#### Scenario: Solo speaks where the arrow is
- **GIVEN** a solo player, offline, with the raft site off the top of the screen
- **WHEN** they say a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

#### Scenario: A friend speaks where the arrow is
- **GIVEN** two players side by side with the raft site off the top of the screen
- **WHEN** the other one says a line whose window reaches the arrow
- **THEN** the arrow is hidden until the line goes

#### Scenario: Solo, the roof is in sight
- **GIVEN** a solo player, offline, in the open a minute before the hurricane
- **WHEN** the roof that the objective row means comes into view
- **THEN** the arrow stands over it pointing down, and it goes away once they are under it
