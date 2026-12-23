## ADDED Requirements

### Requirement: The objective follows the hurricane
While the storm key's hurricane is warned or blowing, the objective row of a player standing on the island SHALL read, in this order: with the raft built and not tied, until 30 s before the storm, "Amarra la balsa ya"; from a minute before the storm until it passes, out in the open, "Busca techo al <rumbo>" with the way to the nearest roof or dry pit ("Cava un hueco en la duna" where there is none), and on a sheltered cell "Aguanta aquí a que pase"; otherwise the usual goal, except that a raft ready to leave reads "Espera que pase el ciclón", because the sea is closed. Each within 27 glyphs. It reads only synced state. The same with exactly 1 player, offline.

#### Scenario: Solo, out in the open
- **GIVEN** a 1-player run on the storm key, offline, with the player on open scrub
- **WHEN** 45 s are left before the hurricane
- **THEN** the row reads "Busca techo al" and the way to the nearest roof, and "Aguanta aquí a que pase" once they are under it

#### Scenario: Solo, with a raft
- **GIVEN** a 1-player run on the storm key, offline, with the raft built and two minutes left
- **WHEN** the player has not tied it, and then ties it
- **THEN** the row reads "Amarra la balsa ya", then "Espera que pase el ciclón"
