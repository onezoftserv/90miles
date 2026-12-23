## Why

A friend who plays from a phone stops and leaps on everybody else's screen: the host's above all. Their steps leave their phone one every sixtieth of a second and come over the line in clumps; the host takes them as they come, so their body stands still while none comes and then does several steps in a frame. Measured on the host's screen with two copies: 13 to 39 leaps a minute on a phone's line, 35 to 48 on one from Cuba, 239 on a phone at the edge of its signal, where they also stand still for 0.3 s of every second.

## What Changes

- A friend from another house is drawn at the pace they made their steps, not at the pace the line brings them: on the host, and on every other client.
- Their body still takes each step the moment it comes, so nothing they do comes later than before. On the host the figure, its name, its bubble and its marks are drawn a little off the body: a step or two on a good line, never over 3 tiles.
- When their steps stop coming, the figure settles where the body stands, on every screen.
- The flame and the light of the lamp in their hand go with the figure, and so does the view of a dead host who watches them.
- **Solo**, and for one's own player: nothing is drawn off its place.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `coop-networking`: ADDED "A friend walks at the pace of their own steps".

## Impact

`player_net.gd`, `host_clock.gd` (a least wait of its own), `snapshot_interpolator.gd` (keeps 32 states); `player.gd` (`drawn_off`) and what draws a body: `player_look.gd`, `creature_look.gd` (a bird on a head), `name_tag.gd`, `speech_bubble.gd`, `body_marks.gd`, `change_floats.gd`, `swing_arc.gd`, `facing.gd`, `light_spot.gd`, `light_look.gd`, `night_darkness.gd`, `take_fly.gd`. Nothing new travels.
