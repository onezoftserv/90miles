## MODIFIED Requirements

### Requirement: The wind is not a walk
A body on its feet that presses nothing SHALL keep its pose and the side it faces while the wind carries it: it stands, crouches or works as it did. One who stands still, seen from the side, with free hands and no gesture running, has the feet apart and planted, and on loose ground (not on rock, coral or a deck) every few pixels a few grains run off under them, down the wind. One that walks SHALL be drawn walking the way it presses, against the wind or with it. Each peer SHALL tell the two apart from what it has: the motion it draws and the wind of the hour; nothing is sent. A frame that takes long does not change this: a figure that is drawn on past the last word of it, ahead of the wind, SHALL be drawn standing there until the wind has come as far. A roof, a wall or a lee that stops the wind stops this too. "Reducir destellos" changes nothing here. The same with exactly 1 player, offline.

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
- **WHEN** one of the computers stops for nearly half a second and goes on
- **THEN** on its screen the other is drawn a little farther down the wind, still with their back to us, and takes no step
