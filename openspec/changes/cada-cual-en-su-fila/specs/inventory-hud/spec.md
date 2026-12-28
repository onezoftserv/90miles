## MODIFIED Requirements

### Requirement: A fire underfoot is seen
A fire a player stands on SHALL be drawn over that player's body, on every peer, and what is on it with it: the sticks and what hangs on them, and the pot. It is there one row past the feet of whoever stands on it, of the lowest of them when they are more, and no nearer to us: whoever and whatever stands in front of it and of them (nearer the bottom of the screen), another player, a palm or another fire, SHALL cover it as they cover anything, while whoever stands on it is still behind the flame. Only the order changes: the fire, its light, its smoke and its reach stay where they are. Exactly 1 player, offline, the same.

#### Scenario: Solo, lighting one where they stand
- **GIVEN** one offline player who lights a small fire where they stand
- **WHEN** it catches
- **THEN** its flames are seen before they take a step

#### Scenario: Solo, a fish on the fire they stand on
- **GIVEN** one offline player who stands on a lit fire and faces away from us
- **WHEN** a fish roasts on its sticks
- **THEN** the sticks and the fish are drawn over their head and not behind it

#### Scenario: Two at one fire
- **GIVEN** a host and a client, one with their feet on a fire with a fish on its sticks
- **WHEN** the other stands 12 px below that fire
- **THEN** on both screens the flame, the sticks and the fish are before the one who stands on it and behind the one in front

#### Scenario: Solo, another fire in front
- **GIVEN** one offline player who stands on a lit fire, with another fire a tile below
- **WHEN** they are drawn
- **THEN** the fire they stand on is before them, and the other one is before that
