## ADDED Requirements

### Requirement: Temporada ciclónica
With Temporada ciclónica the squall pressure SHALL rise 1.0 a second on every island. It is the exception to the rise of "Squall pressure" (`weather-daynight`), from 0.14 to 0.24; the 240 s at the start, the 180 s of rest, the bounds of the goal, the 90 s in which it is felt and the 60 s in which it is warned are as they are, so the first squall falls between 6 and 7 minutes into the run and each of the others 7 to 8 minutes after the one before began, and up to a quarter of a minute later when a fog is warned in between. But for what the next two requirements say, everything a squall does SHALL be what it does today, on land and at sea, for the player and against them: the guard in port once it falls and not before, the catcher filled, the tide's gifts laid again, fires out. The hurricane, the norte, the chances of a squall of the crossing's own and the last crossing's SHALL not change. On the storm key the hurricane takes its place: as it is warned, a squall that was felt or warned SHALL be dropped and no longer felt, and the pressure starts over after the hurricane, as today.

The host SHALL count each squall of the run as it is warned, whoever warned it, on land or at sea, and send the count with the sky's state, so it is kept with the run and a joiner has it. Each after the first SHALL have a line ashore of its own, by its number, said by the player in the place of "¡Se cayó el cielo! No hay candela que aguante esta agua.": it is the exception to "What the weather is good for" (`weather-daynight`), whose lines about the guard and about launching are said once a run each and then give way to it. One that falls with the party at sea takes its number and says none.

It does not go with Operativo nacional nor with Ya tienes expediente, because boats, plane and drone stay in with the rain; nor with Ni un fósforo, whose only fire it puts out; nor with Balsa de segunda mano, because a lone player pays for both with the same raft. With exactly 1 player, offline, the same.

#### Scenario: Solo, the first night
- **GIVEN** one offline player with Temporada ciclónica, on 100 run numbers
- **WHEN** each run reaches its seventh minute
- **THEN** in each one squall has fallen or is falling, none before the sixth minute, and it was felt 150 s before it fell

#### Scenario: Solo, the third
- **GIVEN** the same player on an island with no patrol as the third squall of the run falls
- **WHEN** it begins
- **THEN** they say "La tercera. Esto ya no es mal tiempo: es un horario."

#### Scenario: Solo, on the storm key
- **GIVEN** one offline player with the medida who lands on the storm key with a squall felt
- **WHEN** the hurricane is warned, blows and passes
- **THEN** that squall is dropped as the hurricane is warned, the goal does not ask for a rope because of it, and none is felt until the hurricane has passed and the rest has gone by

### Requirement: An untied raft
With this medida a raft on the beach of any island SHALL offer "Amarrar la balsa" from when a squall is felt until 2 s before it falls, for 1 rope and 3 s of work, fed and worked as a mend is. It is the exception to "Tying the raft down" (`escape-routes`), which offers it only on the storm key, for 2: there it is offered as it was, for 1; to "Raft jobs are shared" (`escape-routes`), by which no job starts until the open one is finished; and to "Squall forecast" (`weather-daynight`), by which a squall that is felt changes nothing. Choosing it SHALL close an unfinished job on the raft as a launch does: what was put in goes back to who put it, and a tie is never refused because a mend is open. Tied, the raft stays tied until it sails, and the rope is spent.

When a squall begins over a built raft that is not tied, it SHALL lose 30 of its integrity (data), never below the 30 a launch asks for, and one below it loses nothing. A tied one loses nothing. A raft being built, one at sea, a boat, a car and a board are not of this. To everybody on that island the row SHALL say, as the squall begins, what a loose raft lost, if it lost anything; and as the squall ends, that a tied one held, if it is still there. Over a raft half built it SHALL say once in the run that the wind had nothing to take. The tie is host state, seen by every client and by whoever joins later, and kept with the run.

While a squall is felt or warned and the raft is built, loose and over 30, the row of the goal SHALL ask for the rope or for setting off, if one could leave now unseen, and for the rope alone while the launch would wait for the dark or somebody has the raft; at 30 or less it says what it said. It comes after the player's own fall, "at sea" and the hurricane's steps, and before the rest: the exception to "Objective at launch and at sea" and "Objective waits for the dark" (`ui-shell`). With exactly 1 player, offline, one does it alone.

#### Scenario: Solo, tied
- **GIVEN** one offline player on a reef with the raft at 80, one rope, and a squall that is felt
- **WHEN** they tie it and the squall has passed
- **THEN** the raft still has 80, the rope is spent, and the row says "La balsa jaló de la soga toda la turbonada, y la soga no cogió lucha."

#### Scenario: Solo, loose
- **GIVEN** the same player who has no rope
- **WHEN** the squall falls
- **THEN** the raft has 50, and the row says it was loose and that it lost 30

#### Scenario: Solo, already battered
- **GIVEN** one offline player whose loose raft has 45, and another's with 20
- **WHEN** a squall falls
- **THEN** the first has 30 and could still launch, and the second has 20 and no row

#### Scenario: Solo, the rope is in the mend
- **GIVEN** one offline player whose only rope is in a half-fed mend, and a squall that is felt
- **WHEN** they choose "Amarrar la balsa"
- **THEN** the mend is closed, the rope is back in hand, and the tie takes it

#### Scenario: Solo, with the patrol in sight
- **GIVEN** one offline player on island 2 by day, the raft at 100 and loose, and a squall that is warned
- **WHEN** they read the goal
- **THEN** it asks for the rope and does not say to set off, for the boats are still out until the rain falls

#### Scenario: Solo, a second squall
- **GIVEN** one offline player who tied the raft and stayed on the island
- **WHEN** another squall falls
- **THEN** it is still tied and loses nothing

#### Scenario: Solo, under a clear sky
- **GIVEN** one offline player with a rope and no squall felt
- **WHEN** they open the raft's jobs
- **THEN** the tie is not among them

#### Scenario: Whoever comes in halfway
- **GIVEN** a host who has tied the raft
- **WHEN** a friend joins
- **THEN** their raft is drawn tied, and their goal does not ask for the rope

### Requirement: A felt squall goes along
With this medida, and with a squall felt and none warned or falling, a crossing SHALL roll none of its own (its dice are thrown and not used). Let t be what the pressure still lacks, plus what is left of any other weather that is warned, for the pressure waits on it. If t + 60 s is less than the crossing's length, the plan SHALL have the warning at t and the blow at t + 60, as with a squall of its own; if not, it has neither, and the sky brings the squall ashore. It is the exception to "Threat plan" (`crossing`), where only a squall already warned or falling follows the riders. The rest of the plan SHALL be what the roll does with any squall that was on its way ("The squall's blow in the plan"). While one is felt or warned the launch prompt SHALL say below that it may catch the riders at sea. With exactly 1 player, offline, the same.

#### Scenario: Solo, out before the rain
- **GIVEN** one offline player who launches 70 s before a felt squall is due to be warned, on a crossing of 120 s
- **WHEN** they land
- **THEN** it was warned while they were at sea and touched nothing there, and it falls over the island 10 s after they step ashore, with time to tie the raft for whoever has the rope in hand

#### Scenario: Solo, caught
- **GIVEN** one offline player who launches 20 s before it is due to be warned, on a crossing of 120 s
- **WHEN** 80 s have passed
- **THEN** it hits the raft as any squall at sea does, once, and the sail gave what it gives from the warning on

#### Scenario: Solo, the same sea
- **GIVEN** the same crossing dealt with that squall and under a calm sky
- **WHEN** the two plans are compared
- **THEN** they last the same, and both have a shark pass or neither has; the other beats are those of "The squall's blow in the plan"
