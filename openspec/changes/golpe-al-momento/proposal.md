## Why

A friend in another house presses the button and sees their arm move when the host has answered: 0.07 s later on a good line, 0.13 s on a phone's, 0.25 s on one from Cuba, up to 0.9 s when the signal is weak (`tools/net/bad_line.py --acts press`, two copies). Their own steps answer at once, their own blows do not, and a fight is where it shows. On an uneven line some blows were also lost: two presses made a weapon's wait apart arrive a little closer together, and the host took the second one for too soon.

## What Changes

- A client draws and sounds its own swing on the frame of the press, by the same rules the host has (the state they are in, the weapon's wait), at the animal its screen shows within reach. When the host's word of that swing comes it is not drawn again.
- What the swing does stays the host's: the harm, the wear, the noise, the energy. The animal's flash shows when the host says so.
- The host takes a client's swing up to 0.15 s before its wait is over, and the next wait is that much longer, so nobody swings faster than their weapon.
- **Solo**, and for the host's own player: as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `player-movement`: ADDED "One's own swing shows at once".

## Impact

`coop_session.gd` (`attack`, `attack_for`, `show_swing`), `pelea.gd` (`begin`, a slack for `swing`). Nothing new travels.
