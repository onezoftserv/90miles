## Why

`uno-se-apura` made the first press of a launch that leaves a friend ashore only a warning. It counts the friends who could still come, and leaves out those whose line fell. But a phone that goes to another app for a moment says so, and the game keeps that friend's body the same way as a fallen line's. So a friend who stepped out to answer a message was left ashore at the first press, with no name in the prompt and nothing said, and came back to an island with no raft.

## What Changes

- A friend whose phone says that they left the game for a moment counts among those a launch would leave: the prompt names them and the first press only warns.
- The second press leaves, as with any friend, and a friend whose line fell and said nothing still asks for no second press.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `escape-routes`: "A friend at their phone is ashore too" is new.

## Impact

- `RouteStay.friends`, read by the host's check, the launch's prompt and the bag's line. Only a phone ever says that it is away, so a party with nobody on a phone plays as before.
