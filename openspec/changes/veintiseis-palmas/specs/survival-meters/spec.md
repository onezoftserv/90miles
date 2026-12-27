## MODIFIED Requirements

### Requirement: Waiting for the raft
While somebody has the party's raft ("A held raft" of `escape-routes`), a player SHALL be able to lie down and wait for it at any hour, on a shaded land cell, by the rules of "Waiting for the dark" and "What refuses and what ends a wait" but for these: no patrol boat needs to be in sight, and neither nightfall nor a clear sea ends it. The siesta comes first in its hours, and by night so does sleep for whoever has a fire or a bed. The shade of his umbrella is enough, day or night, on any island. At the hotel the same holds while the raft is on its hook ("Number seven" of `escape-routes`) and the man of the pedal boats sits by it: any shaded cell will do, day or night, and whoever waits gets up when he goes, to his lunch or for the night, and reads "El de los botes ya se fue. ¡Arriba!". It gives the energy of "Waiting for the dark" and takes nothing of its own. The rest's title and hints speak of the raft and not of the night (`lines.md`). The moment the raft is let go, by any door, whoever is lying down for any reason but the family's bed gets up and reads "Ya soltaron la balsa. ¡Arriba!", with the hours they slept kept; only somebody waiting by day, when a boat would now see it launch, stays down, and waits for the dark. It needs no teammate: at the pace of a rest, one offline player alone sees the eight hours go by in 12 s.

#### Scenario: Solo lets the hours go by
- **GIVEN** one offline player at 08:00 under the umbrella whose raft the clerk has just chained, with thirst 80 and no patrol boat out
- **WHEN** they press rest
- **THEN** the pace is 20 until his hours are up, and they get up with 28.8 less thirst and the raft free

#### Scenario: Solo, night falls meanwhile
- **GIVEN** one offline player with no fire who lies down under the umbrella at 15:00
- **WHEN** night falls at 20:00
- **THEN** they stay down, and get up at 23:00 with the raft free

#### Scenario: Solo asleep by the fire
- **GIVEN** one offline player who sleeps by a fire from 20:00 with two of his hours to go
- **WHEN** they are up
- **THEN** the player gets up at 22:00 and reads that the raft was let go, and may go on sleeping with those two hours counted

#### Scenario: Solo, too thirsty for it
- **GIVEN** one offline player who lies down to wait with thirst 30
- **WHEN** it comes down to 20
- **THEN** they get up, and the clerk still has the raft

#### Scenario: A friend gets the stamps
- **GIVEN** a host lying down to wait and a client at the last window
- **WHEN** the client gets the third stamp
- **THEN** the host's player gets up and reads that the raft was let go

#### Scenario: Solo, until he closes
- **GIVEN** one offline player at the hotel at 15:00 with the raft on its hook, the man of the pedal boats beside it and thirst 80
- **WHEN** they lie down in the shade of the ranchón
- **THEN** the pace is that of a rest, and at 21:00 they get up and read that he has gone, with the raft still on its hook
