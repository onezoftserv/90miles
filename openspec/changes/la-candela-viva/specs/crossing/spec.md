## MODIFIED Requirements

### Requirement: False lights
On the run's last crossing, and on no other, lights SHALL show on the horizon from 55 % of the crossing's length (data). That length, here and below, SHALL be counted without the time of the three lights, so these begin and go out when they always did. The true shore's lights stand on the line the vessel sails, burn steady, are shown to every rider and stay until the coast comes up with its three lights ("Three lights on the coast"), or until the crossing ends where there are none. From 55 % to 85 % of the length, false lights stand 5 tiles off the line on one side, dealt from the run's seed and the crossing's number (about as many runs east as west) and the same on every peer, and flicker; each peer SHALL draw them only while its own player is alive and has Ánimo of 80 or more or is seeing things. A course mark sits under the lights that peer's player trusts: under the false ones while they are drawn, else under the true ones. With "Reducir destellos" on the false lights do not flicker: one of them is out and another one each second, so they are still told from the true ones. All of it SHALL stand where no window of the HUD is, wherever the vessel sits on its way, with a low line of land behind the true lights and none behind the false ones. The lights are drawing only and nothing about them is sent.

The false lights SHALL NOT move the vessel. While they are out there and a shared vessel sits 2 tiles or more off the line on their side, the host SHALL run the crossing's clock at 60 % of its pace, and at its usual pace again as soon as the vessel is nearer the line than that. The other side, the time outside the window, swimmers and boards cost nothing. After 6 s off course in a row every rider reads one line, on the crossing's own line row, saying the lights are not getting closer; it goes when the vessel steers back.

Solo: with exactly 1 player the rule is the same. A lone rider who holds the line loses nothing, and the line after 6 s stands in for the teammate who would have said it.

#### Scenario: Only the last crossing
- **GIVEN** a crossing that is not the run's last
- **WHEN** it runs to 70 % with the vessel 3 tiles east of the line
- **THEN** no lights show and its clock ran at its usual pace

#### Scenario: Two riders, two horizons
- **GIVEN** the last crossing at 60 %, one rider with Ánimo 100 and one with Ánimo 60
- **WHEN** each looks at the horizon on their own peer
- **THEN** the first sees the steady lights ahead and flickering ones to one side, with the course mark under the flickering ones; the second sees only the steady lights, with the mark under them

#### Scenario: Following them costs time until someone steers back
- **GIVEN** the last crossing inside the window, the false lights to the east
- **WHEN** the vessel sits 2 tiles east of the line for 10 s, then 1.5 tiles east for 5 s
- **THEN** the clock advanced 6 s in the first 10 and every rider read the line; in the next 5 it advanced 5 s and the line was gone

#### Scenario: One offline player holds the course
- **GIVEN** one offline player with Ánimo 100 on the last crossing, who never leaves the line
- **WHEN** the crossing runs
- **THEN** they saw both sets of lights, and the crossing ended at its plan's length

#### Scenario: The false lights go out before the landing
- **GIVEN** a last crossing of 160 s, at 130 s
- **WHEN** any rider looks at the horizon
- **THEN** only the steady lights show, and being off the line costs nothing

#### Scenario: Solo with reduced flashes
- **GIVEN** one offline player with Ánimo 100 and "Reducir destellos" on, on the last crossing at 60 %
- **WHEN** they watch the horizon for six seconds
- **THEN** exactly one of the false lights is out at any moment, a different one each second, and the true ones are all lit

#### Scenario: Solo, nothing covers them
- **GIVEN** one offline player with Ánimo 100 on the last crossing at 57 %, with the run's HUD up
- **WHEN** the vessel sits anywhere from its furthest west to its furthest east
- **THEN** both shores, with their marks, are inside the screen and clear of every window of the HUD

#### Scenario: Either side
- **GIVEN** the last crossing of a hundred runs with 1 player, one run seed each
- **WHEN** the false lights show
- **THEN** they stand to the east in 35 to 65 of them and to the west in the others
