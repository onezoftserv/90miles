## Why

Friends who begin a run together from the lobby never saw who waits on the first island. The host builds that island when the lobby opens, so the lady of the cayo (half the runs) and Marisol (one in five) were put in their place, and told of, while there was nobody to hear. On the host's screen Marisol stood under her palm. On the friends' screens there was an empty palm, and no way for them to talk to her or take her along. Somebody who joined with the run already going did see her, because a late joiner is told everything.

## What Changes

- When a run begins, everybody from the lobby hears what somebody who joins later hears: who stands on the island, and whatever else the host already holds of it. A run left for later already did this; now every run does.

## Capabilities

### New Capabilities
- none

### Modified Capabilities
- `coop-networking`: one more requirement beside "Join request".

## Impact

`coop_session.gd` (`begin_run`, `_catch_up_all`). No new message: the ones a late joiner gets, once more, to each friend as the run begins. A lone player is told nothing, as before.
