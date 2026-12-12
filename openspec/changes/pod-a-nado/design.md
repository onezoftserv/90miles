# Design: pod-a-nado

- **D1 Reuse the sighting's frames.** The 48x16 pod sheet already shows three dolphins arching in turn; two of them flank the swimmers, so no new art and one look for the pod everywhere.
- **D2 A scene node, not a `crossing.gd` edit.** The look reads its parent every frame, like `CrossingDeck`, so the crossing's logic file (busy in other threads) is untouched.
- **D3 Peer clock.** The frame is picked from the peer's own time; nothing is synced.

## Reference games

Art only: no mechanic (time, meters, stealth, generation, AI, items) is designed or changed, so none is borrowed. It follows how the crossing already draws the shark's fin beside the vessel.
