## Why

A friend in another house sees a moray rise, steps back in time, sees that they are out of its reach, and is bitten. Two copies, the same step back a quarter of a second after the tell shows: the host's player was never bitten; a client was in half of the tries on a good line between two houses of one city, and in every one on a phone's or a far one. The host shows the tell late by one half of the way and hears the step late by the other half.

## What Changes

- When its tell is full an animal is drawn striking, on every screen, as it always was. If it strikes at a friend, its harm waits for as long as that friend's line takes, there and back, and at most 0.35 s; then it falls on them only if they are still in its reach. So whoever is out of reach when they see it strike is not hurt.
- The tell itself fills at the pace it always had.
- The same for the soldiers' hand on a shoulder and the boat that hauls a swimmer.
- Every message of a client says the newest state of the host's it has seen, and the host measures the line from that.
- **Solo**, and for the host's own player: nothing waits. Every strike falls on the frame it fell.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `creatures-ai`: ADDED "A dodge counts on every line".
- `art-pass`: ADDED "A strike is seen when it is let go": a full windup is drawn as the strike, except by an animal that runs in to bite and by the birds that wait for a fish.

## Impact

`game/scripts/net/`: `reaction_line.gd` (new), `intent_runs.gd` (four more bytes a message), `player_net.gd`; `coop_session.gd`; `creature_world.gd` (`line_wait_s`) and one line in each brain that strikes; `boat_chase.gd`; `creature_tell.gd`, `creature_anim.gd`, `creature_beats.gd` and three rows of `creature_art.tres`. A network message changes, so the version check keeps older copies apart.
