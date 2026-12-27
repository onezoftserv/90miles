## MODIFIED Requirements

### Requirement: The objective follows the hurricane
While the storm key's hurricane is warned or blowing, the objective row of a player standing on the island SHALL read, in this order: a friend on the ground, when that comes first ("The goal while a friend is on the ground"); with the raft built and not tied, until 30 s before the storm, "Amarra la balsa ya"; from a minute before the storm until it passes, "Busca techo al <rumbo>" with the way to the nearest roof or dry pit that the surge has not taken and will not take, or, once the storm blows, to any roof if that is nearer, since one with the sea on its floor still shelters (the nearest cover of all when none lasts; "Cava un hueco en la duna" where there is none), and on such a cell "Aguanta aquí a que pase"; otherwise the usual goal, except that a raft ready to leave reads "Espera que pase el ciclón", because the sea is closed. Each within 27 glyphs. It reads only synced state. The same with exactly 1 player, offline.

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
- **GIVEN** the same player under the rental shack's roof, and then in the back of it, behind the roof
- **WHEN** the hurricane blows and the surge has come in there
- **THEN** the row reads "Aguanta aquí a que pase", and then "Busca techo al" and the way to that same roof

#### Scenario: Solo, in a pit on the beach
- **GIVEN** a 1-player run on the storm key, offline, with the player in a pit on the second ring of the beach
- **WHEN** the hurricane has blown for 10 s
- **THEN** the row reads "Busca techo al" and the way to a cover that lasts
