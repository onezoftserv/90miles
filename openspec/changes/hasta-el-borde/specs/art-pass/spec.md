## MODIFIED Requirements

### Requirement: The sea takes what it reaches
What lies on the ground that a rising sea takes for good (the hurricane's surge, the king tide, the high tide that takes a pool's catch back) SHALL be drawn where it lies, whole, for as long as any of the ground under it that the sea takes is drawn dry, and SHALL go under as the drawn edge of the water gets to it, wherever in its cell it lies, by the water or by the land; ground beside it that stays dry SHALL NOT hold it back. It goes in three steps of 0.15 s, lower at each, with what is under the water line cut off, its foot on that line, in whole pixels, with no shadow and no sparkle. It SHALL NOT be gone in one frame, neither from dry sand nor from the open sea. A pool is water already: its catch goes down as the tide turns. What is on its way there from a hand, or still waits for the swing that throws it, comes down first and goes under after.
A lamp or a torch that burns there SHALL go out with its first step down: its flame is gone in that frame, and its pool and the clear place it opens in the night close in steps as those of any light that goes out. None of them SHALL be drawn on the open sea, nor come on again when the host takes the thing. Every rule reads the light as before, until the host takes it.
Each peer SHALL draw this by its own edge, with nothing sent, for the things that the rules' turn found there: those that do not float. One who comes in as a ring goes under SHALL see go what that ring takes, and what lies on the rings before it stay. A thing SHALL be offered to a player until it has gone under on their own screen, and not after; whoever picks it up before has it. A guest's press is the host's to judge, by what lies there and not by its own drawing: a guest can still take a thing that has gone under on their screen until the host takes it, and only their prompt stops. What goes under and is not taken after all SHALL be seen again, whole. The everyday tide, which takes nothing from its band, and the final bar's flood leave things lying as before. The same with exactly 1 player, offline.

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

#### Scenario: Solo, a lamp by the water's side of its cell
- **GIVEN** one offline player on the storm key in the hurricane at night, who sets a chismosa down with their feet almost in the water, on the second ring, and another two steps farther in
- **WHEN** the surge takes that ring
- **THEN** the first goes under as soon as no dry ground is drawn under it, though most of its cell is still dry, and the second burns on until the edge has got to it too

#### Scenario: Solo, a rope beside the ground that stays
- **GIVEN** one offline player on the storm key in the hurricane, with a rope set down on the landward side of the last cells that the second ring takes
- **WHEN** the surge takes that ring, and the computer stops for a second while the edge runs in
- **THEN** the rope begins to go under as the edge gets to where it lies, though the sand behind it stays dry, and is not gone whole from the sand when the host takes it

#### Scenario: Solo, a rope let go of as the sea comes
- **GIVEN** one offline player in the king tide, with the edge of the sea just over the sand before them
- **WHEN** they let a rope go there
- **THEN** it is seen whole on its way down, lies there, and goes under then

#### Scenario: Solo, a tide that does not come
- **GIVEN** the same player, with a rope that has gone under before the turn
- **WHEN** the turn does not come after all
- **THEN** the rope is seen again where it lay, whole

#### Scenario: Two screens
- **GIVEN** a host and a guest on the storm key, whose edges are not at the same place in the same frame
- **WHEN** the surge takes a ring with a rope and a cloth on it, and the guest's player picks up the cloth before the water gets there
- **THEN** each screen shows the rope going under, and a lamp beside it going out, as its own edge gets to them, the cloth is the guest's, and the rope is gone on both when the host takes it

### Requirement: The wind is not a walk
A body on its feet that presses nothing SHALL keep its pose and the side it faces while the wind carries it: it stands, crouches or works as it did. One who stands still, seen from the side, with free hands and no gesture running, has the feet apart and planted, and on loose ground (not on rock, coral or a deck) every few pixels a few grains run off under them, down the wind. One that walks SHALL be drawn walking the way it presses, against the wind or with it. Each peer SHALL tell the two apart from what it has: the motion it draws and the wind of the hour; nothing is sent. A frame that takes long does not change this: a figure that is drawn on past the last word of it, ahead of the wind, SHALL be drawn standing there until the wind has come as far, and the wind SHALL be counted for all the time that is drawn, also where the frame says that less has gone by. So it holds however long a computer stops, on its own screen and on everybody else's. A roof, a wall or a lee that stops the wind stops this too. "Reducir destellos" changes nothing here. The same with exactly 1 player, offline.

#### Scenario: Solo, standing in the hurricane
- **GIVEN** one offline player on open sand in the hurricane, facing the sea, who presses nothing
- **WHEN** the wind carries them four tiles
- **THEN** they are drawn standing, facing the sea, and grains run off at their feet, and no step is drawn

#### Scenario: Into the wind
- **GIVEN** the same player
- **WHEN** they press against the wind
- **THEN** they are drawn walking against it, though they gain little ground

#### Scenario: A client sees the host carried
- **GIVEN** a host and a client in the hurricane, both standing
- **WHEN** the wind carries both
- **THEN** each peer draws both standing

#### Scenario: A long frame
- **GIVEN** the same two in the hurricane, both standing with their backs to us
- **WHEN** one of the computers stops, for a third of a second or for two seconds, and goes on
- **THEN** on both screens each is drawn farther down the wind, still with their back to us, and takes no step

#### Scenario: A friend who walks after a stop
- **GIVEN** a friend who walks with the wind
- **WHEN** the other computer stops for a second and goes on
- **THEN** they are drawn walking again on its screen within a tenth of a second
