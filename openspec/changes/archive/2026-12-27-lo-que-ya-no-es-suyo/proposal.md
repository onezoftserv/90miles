## Why

`las-letras-en-su-sitio` (#737) took the ring and the prompt away the moment a held job stops being that player's, and says that what the hold would have done at its end is then not done. Aboard that is so. Ashore the ring went and the thing was done all the same: a *fogatica* lit itself, with its wood, its tinder and its energy, after a thieving crab had come within reach of the net in that player's hand; and a raft sailed with a mend open, because a friend had brought the last piece while the launch was being held.

`el-rayo-ya-cayo` (#741) writes "Viene un rayo" for the second and a half a bolt takes to fall. In a full window the row with the least time left gives up its place, which until then was the oldest. Now it was the bolt's, the newest and the only one that warned of a danger.

Two smaller ones. The thought about sun and rain together came up over the head of somebody in the middle of a talk. And a needlefish leaping at the stove's light, which hurts whoever sits beside it, did not count as something that hunts: the player went on thinking aloud, behind a bubble that hid the fish.

## What Changes

- A hold that stopped being that player's does nothing at its end, whatever it is on, and costs nothing.
- What is about to fall keeps its written row until it falls: it gives it up to no other sound.
- The sunshower's thought waits for a talk and for what they are saying, as every thought does.
- A needlefish as it leaps counts among what hunts.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `inventory-hud`: new, "What stopped being theirs is not done".
- `ui-shell`: "Sounds in writing".

The sunshower and the needlefish are already in `ui-shell` "Your own head waits its turn" and `art-pass` "Thoughts wait while something hunts".

## Impact

- Code: `InteractionHold.update`, `WrittenSounds`, `SquallForecast.step`, `Hunt.ALSO_NEAR`.
- The first one is a rule of the simulation, asked by the host as a hold reaches its time. The other three draw or say, each peer on its own screen. Nothing new is sent and no save changes.
- One player and four alike.
