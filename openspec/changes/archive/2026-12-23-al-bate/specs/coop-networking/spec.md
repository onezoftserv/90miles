## ADDED Requirements

### Requirement: Batting
A ball (data: a coconut, a noni, the old baseball) thrown to a teammate on dry land with free hands and a stick (data: driftwood, hardwood, the shovel oar) in hand SHALL be a pitch that takes 0.9 s to arrive. The first press of the attack button by that player before it is settled is a swing at the ball and strikes no creature. The host measures how far the press was from the arrival, less the time that player's connection takes (at most 0.4 s): within 0.07 s it flies 10 tiles, within 0.18 s 6 tiles, pulled up to 40 degrees to one side when early and to the other when late, within 0.28 s it is a foul of 3 tiles, and otherwise a strike that lies behind them. A coconut goes 65% of that and a noni 80%. Without a swing they catch it as they would any throw.

A batted ball comes down on ground a player can reach, never in the water. A teammate within 1.25 tiles of that place, hands free and with room, has it; otherwise it lies there. A hit gives the batter and the pitcher 4 Ánimo, and a catch gives it to who caught it, each at most once in 240 s; the hit is heard 4 tiles around. Every peer SHALL see the pitch, the ball in the air and where it will come down, and read the lines, in Spanish and English. The give key's line says when a throw will be a pitch.

#### Scenario: Not swung at
- **GIVEN** a teammate 5 tiles away with driftwood in hand
- **WHEN** a coconut is thrown to them and they press nothing
- **THEN** they have the coconut

#### Scenario: Right on it
- **GIVEN** the same pitch, and a third player standing where the ball will come down
- **WHEN** the batter presses the attack button as it arrives
- **THEN** it flies past the pitcher, the third player has it and calls the out, and all three gain 4 Ánimo

#### Scenario: Three strikes
- **GIVEN** a batter with two strikes
- **WHEN** they swing far too early
- **THEN** they say that they are struck out, and the ball lies behind them

#### Scenario: Over a connection
- **GIVEN** a client's player with a stick in hand and a pitch from the host's player
- **WHEN** they press the attack button as the ball arrives on their own screen
- **THEN** the host counts it as on time

#### Scenario: Solo
- **GIVEN** exactly 1 player, offline, with a stick in hand and a coconut
- **WHEN** they press the attack button
- **THEN** they swing as before, and nothing is pitched
