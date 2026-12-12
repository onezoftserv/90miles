## Context

Godot resolves an RPC on the receiver by node path. A message for a node the receiver lacks is an engine error there, before any of our code runs, so the only fix is not to send it.

## Decisions

- **The launch.** Godot finds an RPC's node by its cached object, so a raft taken out of the tree but not yet freed still gets a message (the coop-party-run guard drops it); once freed, the path is looked up and fails. The host sends the departure first and must keep doing so (a client's crossing must exist before the host's plan reaches it), so the locker's unload, which comes after, sends nothing: the client's raft is going anyway, and the stacks cross on the host (IslandTravel cargo).

- **Who gets island messages.** `CoopSession.run_peers(node)` lists the connected clients that have a player in the run (`peer_ids()` without the host). A client is in that list once the host accepted its join and spawned its body, and the join reply (world state, island) went out in the same call, so every message after it lands after the client built the host's island. Under no session (bare tests) it is every connected client.
- **Which senders.** The raft (`receive_state`), its locker and stove (relayed through the raft) and synced build sites (`receive_party`, `receive_state`), the ones a joiner's starting island may lack. Per-peer `rpc_id` instead of `rpc`; the state each sends is unchanged. A joiner keeps asking for each node's state once it has it (`ask_for_state`, `send_state_to`).
- **Rejected: a client-side guard.** The error is raised by the engine while resolving the path; no script on the client sees it.
- **Weather in the run.** Pinning the sky by force would hide a squall that real players meet; the run waits for the clear sky the dolphins need (up to 400 s), as players would.
- **Views.** StateSync health is unreliable and sent every 50 ms; a client in a 1-3 s island-making frame can answer a view request before that packet lands. One retake after 2 s keeps a real, lasting desync a failure.

## References

None borrowed: this is our own netcode and test script.
