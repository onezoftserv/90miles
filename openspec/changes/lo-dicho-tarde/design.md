## Context

Read on 2026-12-23. Nothing was run.

- Of the 244 messages in `game/`, six are not reliable. Two are plain loose ones and already right: `CoopSession.still_here` and `CoopSession.submit_intents`, which carries its own numbers. Four are `"unreliable_ordered"`: `Crossing.receive_steer`, `HeavyLoads.receive_spots`, `Cangrejos.show_crabs` and `Cangrejos.request_walk`, the only one a player sends.
- In Godot 4.7.2 (`enet_multiplayer_peer.cpp`, `put_packet`) loose messages, ordered or not, go in one of ENet's channels and reliable ones in another, so the ordered ones keep their order among themselves, the reliable ones theirs, and neither against the other.
- That Steam's add-on sends this mode as reliable is what `docs/v2/steam.md` found (Q5). It was not tried.
- The game already drops old news in two ways: by a number (`CoopSession._receive_intent`) and by the host's step (`HostClock.step_now`, sixtieths of a second; `SnapshotInterpolator.push` and `HostClock.hear` drop by it).

## Goals / Non-Goals

**Goals:** no message of the game asks for "loose and in order"; an old one never undoes a newer one, whichever way each travelled.

**Non-Goals:** sending less or more often; the look of what is moved.

## Decisions

- **D1. The raft: the crossing's own clock.** `receive_steer` already carries the host's `elapsed_s` and does not use it. The client keeps the newest it has **heard**, from `receive_steer`, from `receive_state` and from the snapshot a newcomer starts with, and drops only a place of the raft that is **older** (never the rest of a `receive_state`), not one that is equal: the state and the place of one step carry the same time, and so would two good places if a fitting ever stopped the clock (`CrossingSail.pace` allows a zero; today's sail is 1.25). It is never compared with the client's own `elapsed_s`, which runs ahead between messages. It starts again with each crossing, because the crossing is a new node.
- **D2. The heavy finds: the host's step.** `receive_spots` and `receive_load` both carry `HostClock.step_now()`. A find takes a place only from a message whose step is not older than the last one heard **for that find** by either road, so a reliable word about one find does not silence the places of another. A find whose own first `receive_load` has not come takes no place: a client that has just landed asks for them all (`request_state`), and until the answer comes the loose ones may be the last island's.
- **D3. The crabs: the host's step** in `show_crabs`, one number for the whole picture, because each message holds every crab.
- **D4. The crab's walk: a number the player's game counts.** One for each `Cangrejos` node, raised at every `walk()`. The host keeps the last one of each peer for as long as the node lives, not in the `Crab`, so a walk of the crab before this one does not push the new one. It takes only a larger number, and forgets a peer's when that player leaves. A game that sends an enormous number silences only its own crab.
- **D5. A test for the rule and not only for the four.** One test reads every message of the game (`NetVersion.messages()` has each one's mode) and fails if any asks for the ordered mode, saying to use a number.

## References

- **Shattered Pixel Dungeon, Brogue CE, DCSS:** nothing. The first two have one player, and Crawl's server sends its players text over a line that keeps the order by itself.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`): its host also tells places without waiting for an answer. How it drops old ones is not public. Nothing borrowed.

## Risks / Trade-offs

- **A stop that is lost** (the raft stands still, the crab stops) is put right as today: by the next `receive_state` within a second, and by the half second a walk lasts.
- **The stamp changes**, so copies from before and after do not meet, and no release names an older one with `--meets`. It goes in one release with the other changes of v2 that add messages.
- **Steps start at zero with the host's program.** A host who closes the game and opens the party again is another connection and another node on every client, so no old number is left.
