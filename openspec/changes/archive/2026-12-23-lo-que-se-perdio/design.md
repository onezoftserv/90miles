## Context

Each fault is something the host told a joiner too early, too late or never.

## Decisions

- **D1. Flags first.** `_admit` and `_reclaim` send `receive_run_flags` before `receive_world_state`; reliable RPCs keep their order. The handler only sets the run record (nothing listens on a client), so it needs no island and no body. Rejected: reading the island's gate and the crossing's lamp again when flags arrive.
- **D2. The history is one world-state entry**, `history`: `"index|id"` strings, each pair once at its latest stay, at most `MAX_HISTORY`. One list keeps an index and its id together when an entry is dropped. Off the graph is read from the island's layout, so it is not sent. `follow` sets it before it loads the island.
- **D3. The chest uses `join_state_sent`**, as the set pieces and the buried caches do.

Not in this change: what a rejoined player's own libreta showed from a lookout.

## References

No reference game was studied: this only restores rules already decided, and adds no mechanic.
