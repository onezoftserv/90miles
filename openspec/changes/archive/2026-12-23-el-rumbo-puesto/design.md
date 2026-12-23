## Context

Both values are read from somewhere that does not last: the raft's heavy cargo from a session meta the landing consumes, the needle's choice from the bags as they are now.

## Decisions

- **D1. The landing keeps the ids.** `_landing` copies the meta and `land_again` sets it again, so the finds come ashore the way they did. A run kept before this has none.
- **D2. Only the party's own finds are counted.** The finds unloaded at a landing are marked `brought`; the save counts those not used up, with what was laid into a build site as before. The island's own finds do not stand in for them.
- **D3. The lock remembers the detour.** `lock_heading` keeps `secret_detour()` and it answers that until the next island.

## References

This only restores rules already decided, so nothing new is borrowed from the reference games.
