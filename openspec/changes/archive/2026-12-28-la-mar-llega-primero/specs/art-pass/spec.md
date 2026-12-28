## ADDED Requirements

### Requirement: The sea takes what it reaches
What lies on the ground that a rising sea takes for good (the hurricane's surge, the king tide, the high tide that takes a pool's catch back) SHALL be drawn where it lies, whole, for as long as the ground under it is drawn dry, and SHALL go under as the drawn edge of the water gets to it: three steps of 0.15 s, lower at each, with what is under the water line cut off, its foot on that line, in whole pixels, with no shadow and no sparkle. It SHALL NOT be gone in one frame, neither from dry sand nor from the open sea. A pool is water already: its catch goes down as the tide turns.
A lamp or a torch that burns there SHALL go out with its first step down: its flame is gone in that frame, and its pool and the clear place it opens in the night close in steps as those of any light that goes out. None of them SHALL be drawn on the open sea, nor come on again when the host takes the thing. Every rule reads the light as before, until the host takes it.
Each peer SHALL draw this by its own edge, with nothing sent, for the things that the rules' turn found there: those that do not float. A thing SHALL be offered to a player until it has gone under on their own screen, and not after; whoever picks it up before has it. A guest's press is the host's to judge, by what lies there and not by its own drawing: a guest can still take a thing that has gone under on their screen until the host takes it, and only their prompt stops. What goes under and is not taken after all SHALL be seen again, whole. The everyday tide, which takes nothing from its band, and the final bar's flood leave things lying as before. The same with exactly 1 player, offline.

#### Scenario: Solo, a rope on the second ring
- **GIVEN** one offline player on the storm key in the hurricane, with a rope and a tied bundle lying on the second ring
- **WHEN** the surge takes that ring
- **THEN** the rope lies there whole, and can be picked up, until the edge of the sea is over it; then it goes down in three steps and is gone, and the bundle stays

#### Scenario: Solo, a lamp on the second ring at night
- **GIVEN** one offline player on the storm key in the hurricane at night, with a lit chismosa set down on the second ring
- **WHEN** the surge takes that ring
- **THEN** it burns until the edge of the sea is over it, its flame is out with its first step down, its light closes round it, and the open sea is dark there from then on

#### Scenario: Solo, the king tide's edge comes first
- **GIVEN** one offline player on a king-tide run's sandbar, with a rope by the water and a cloth well up the sand
- **WHEN** the edge of the king tide comes in over them, in the seconds before 15:00 and after it
- **THEN** the rope goes under first and the cloth when the edge gets to it, and neither is seen lying whole on the sea

#### Scenario: Solo, a tide that does not come
- **GIVEN** the same player, with a rope that has gone under before the turn
- **WHEN** the turn does not come after all
- **THEN** the rope is seen again where it lay, whole

#### Scenario: Two screens
- **GIVEN** a host and a guest on the storm key, whose edges are not at the same place in the same frame
- **WHEN** the surge takes a ring with a rope and a cloth on it, and the guest's player picks up the cloth before the water gets there
- **THEN** each screen shows the rope going under, and a lamp beside it going out, as its own edge gets to them, the cloth is the guest's, and the rope is gone on both when the host takes it

## MODIFIED Requirements

### Requirement: Lightning on screen
Each peer SHALL draw a marked strike as a crackle on the ground at its spot for the whole tell: crooked sparks on a ring that closes on the spot in three stages, more of them each time, over a lit patch that grows, and at the end sparks that climb from the spot. A fallen one SHALL be drawn as a jagged bolt from the top of the view down to the spot for a fifth of a second: a thick forked stroke, a dark gap, a thin second stroke, with a burst and a ring where it lands. After it a broken glow hangs for a quarter of a second, and on dry land the ground is left burnt for the tuning's `scorch_s`, with embers and two puffs of smoke at first; in the water and at sea nothing is burnt. A sea that comes in over a burnt spot, on the island where it is, SHALL wash it off as the drawn edge of the water passes it: its embers go out and the spot goes in three steps over 0.6 s, while the smoke goes on up. The sparks, the jags, the forks and the burnt spot come from the strike, so every peer draws the same. The mark and the bolt are seen through the dark of the storm and the night. Drawing only.

#### Scenario: Marked and fallen
- **GIVEN** one offline player out in the hurricane
- **WHEN** a strike is marked at their feet and falls 1.5 s later
- **THEN** the crackle is drawn at their feet until the bolt falls, the bolt is drawn for 0.2 s, its glow is gone within half a second, and a burnt spot stays on the sand and wears away

#### Scenario: The same bolt everywhere
- **GIVEN** a host and a client watching the same strike fall
- **WHEN** each draws the bolt
- **THEN** both draw the same jags, and the same burnt spot in the same place, with nothing sent for it

#### Scenario: The mark closes in
- **GIVEN** a marked strike
- **WHEN** its tell runs from start to end
- **THEN** its sparks are 3, then 5, then 7, on a ring that narrows, and in the last third some climb from the spot

#### Scenario: Still with reduced flashes
- **GIVEN** "Reducir destellos" on and one offline player
- **WHEN** a strike is marked and falls
- **THEN** the mark is one steady ring that closes on the spot, the bolt is one steady pale stroke for a fifth of a second, and the ground is left burnt as before

#### Scenario: Solo, the sea washes a burnt spot off
- **GIVEN** one offline player on the storm key, a spot burnt on the first ring and another up the beach
- **WHEN** the surge comes in over the first ring
- **THEN** the first spot is whole while the sand under it is dry, goes in steps as the water runs over it and is not seen on the sea, and the other stays
