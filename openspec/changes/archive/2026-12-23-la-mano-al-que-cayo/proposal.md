## Why

Two real windows, 2026-12-23: a squall threw both players off the raft. The host's window said "[E] Subir a la balsa". The other one, the friend who had joined, said nothing, and they drowned beside the raft with the key that saves them unnamed. The climb points and the pull handles were only turned on where the crossing is simulated, on the host. The key did work: the host decides it. So for everybody but the host a crossing never said how to get back aboard, nor to pull a friend in; it offered to plug a leak instead.

The red mark over a friend who has just gone down was also drawn on top of the words of whoever was talking there.

## What Changes

- Every player of the crossing reads the same rescue prompts as the host: in the water by the raft, climb aboard; aboard with somebody in the water within reach, pull them in, before any other job.
- The mark over a fallen friend stands over what is written there.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `crossing`: new requirement "Every rider reads the rescue prompts".
- `ui-shell`: "Death moment": the mark keeps off the words.

## Impact

`crossing.gd` (a client refreshes the rescue points each frame, as it did the paddles, the leaks and the flotsam), `body_tells.gd`, `change_floats.gd`. Nothing new is sent and the host decides as before.
