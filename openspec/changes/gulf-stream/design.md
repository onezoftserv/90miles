# Design: gulf-stream

## Shape

A third raft variant, like the tarp sail, gated by instruments and a skill instead of a fitting and a wind, with the instruments laid on the island like the wreck's parts. No new code beyond data: drift, overshoot, the hand-over, `SKILL_AT_LEAST` and the finds came with `tarp-sail` and `wreck-repair`.

## Decisions

1. Decided: **a raft variant, raft-sized**, because the design says "raft-sized" and the Stream is where the raft goes, not a vessel of its own; the raft is beached on arrival unless it overshoots.
2. Decided: **all three needs on the sender**: compass and charts in the sender's hands and the sender a navigator, because `ConditionCheck` reads item scopes as the actor (pooled inventories are not built) and the navigator is who reads them. A party sends its navigator to the raft.
3. Decided: **navigator = Maestro or Navegación 2**, the same people §8 names as cancelling drift, so the requirement and the crossing agree. Navegación 2 needs 30 XP, which two or three landed crossings give (8 each plus 3 a minute), so a solo non-Maestro reaches it by the reef.
4. Decided: **found by carrying the charts**, because the charts' text marks the Stream; the map without north is another item and never finds it.
5. Decided: **the island lays a compass and the charts**, because the charts are laid nowhere else; with the instruments assured, the skill is the real gate.
6. Decided: **fast and easy to overshoot**: 40–50 s and a 2 tiles/s current. While the navigator is aboard the push is cancelled, so a careful crossing never drifts; the risk is falling in (a rock, a shark, a squall untied): 20 s in the water with nobody else aboard reaches the 40-tile line. With others aboard steering it is 80 s, so a party protects its navigator by staying on.
7. Decided: **overshoot as in tarp-sail**: the riders land on the next island, 30 energy down, and the raft is lost.

## Reference games

`reference/` is cloned. Ideas and structure only; nothing copied.

- **DCSS**, `crawl-ref/source/cloud.cc`, `start_still_winds` / `end_still_winds`: a skill or item that switches off an environmental push. Borrowed: an instrument that cancels the force while it is in play. Rejected: a timed effect; ours holds while the navigator is aboard.
- **Brogue CE**, `src/brogue/Items.c`, `updateFloorItems` (items on moving water drift): water that carries what is not held. Borrowed: the unheld raft drifts.
- **Shattered Pixel Dungeon**, `items/quest/` (quest items generated for their quest's level): the instruments come with the island that offers the route. Borrowed as in wreck-repair.
- **Don't Starve Together**, wiki pages *Steering Wheel* (steering only matters with a sail) and *Anchor* (lowering stops drift). Borrowed: drift that someone must actively hold against. Rejected: DST has no ocean current to read; our navigator replaces both wheel and anchor.

## Risks

- Navegación 2 may come late for a solo non-Maestro whose crossings were short; the raft stays guaranteed.
- A party may lose its only navigator overboard; that is "easy to overshoot".
