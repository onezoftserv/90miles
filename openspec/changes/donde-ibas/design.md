## Context

`intent-delivery` made each message repeat up to 7 unacknowledged intents, so 7 lost messages in a row cost nothing. A cut loses 30 messages in half a second. When the line is back the first message starts 8 intents before the newest, the host steps those, and the rest are gone: it puts the player that far back.

Two copies, both players walking, the line cut for a while and then the host frozen for a while (`tools/net/bad_line.py --acts walk,cuts,stalls`; the lines are in `sin-brincos`'s design.md). How far the client's own player is thrown on their screen, px, before → after:

| | casa | movil | cuba | mala |
|---|---|---|---|---|
| cut of 0.5 s | 25 → 0 | 29 → 0 | 46 → 0 | 24 → 0 |
| cut of 1 s | 13 → 0 | 15 → 0 | 17 → 0 | 20 → 0 |
| cut of 2 s | 22 → 0 | 25 → 0 | 28 → 0 | 32 → 0 |
| cut of 3, 5 or 8 s | 22 → 0 | 29 → 0 | 36 → 0 | 41 → 0 |
| the host frozen 2 s or more | 34 → 0 | 35 → 0 | 35 → 0 | 30 → 0 |

A client sends 33 kbit/s while it walks (it was 100).

## Decisions

- **D1. Runs, not intents.** A direction, the buttons and the press count stay the same for many frames in a row. A run is 10 bytes, with a head of 12 for the whole message: 22 bytes for a straight walk against 136 for eight intents one by one. That is what makes "everything not acknowledged" affordable in every message, and it costs less than before.
- **D2. A stick that turns has its own limit.** It makes a new direction each frame, so a run each. The usual message holds 16 runs, about the size of the old one, and 15 lost messages in a row cost nothing.
- **D3. Whole once the host has acknowledged nothing for 0.1 s.** Host states come every 0.05 s and each acknowledges three more steps. What counts is what it has, not that it is heard: with only the way there cut, its states go on coming, and a stick's first steps were lost for good after a third of a second. From then on a message is whole, up to the 150 intents a client keeps (1.5 kB at the worst). A long one goes out one frame in three, into a line that may be dead.
- **D4. Nothing shorter goes out until the host has caught up.** The host applies intents in order and never goes back. A short message that arrived before the whole one would make it skip the rest for good, which is the throw this change removes. So in those frames the client sends nothing.
- **D5. The host takes 2.5 s at once.** A player stands still after 2 s without a word from the host (`PlayerNet.SILENCE_S`), so that is the most anybody walks unseen; the rest is what was on its way and the jitter after. The limit is there for cheats: a burst of 2.5 s once, never lasting speed. The owner chose the 1.25 s (2026-11-14) for a host that hitches for a second; the reason is the same and the hitch is longer.
- **D6. The host walks them there, eight steps a frame.** Two seconds of walking take a quarter of a second on the host's screen, where the friend is seen to run to their place. Putting them there at once would skip what lies on the way: a hole, a crab, the water's edge.
- **D7. The world is still the host's.** What bit the player while they stood in the host's world, bit them. Their steps are saved, not their luck.
- **D8. One time step a message.** A client's physics step never changes while it plays; the head says it once. If it does change, a message holds the intents of the new one and the older are lost like any others.
- **D9. The host reads it strictly.** A message that is not a head and whole runs, or that names more intents than a client keeps, is nothing.
- **D10. Who cannot be told stands still.** On the worst line a longer cut still threw by 11 to 21 px: what was on its way when the line went (up to 0.4 s) and the 2 s after it are more than the 2.5 s a client keeps. So a player whose untold steps fill that room stands still until the host has some. The same holds when only the way to the host is dead. The notice row says so in both cases. A press of the button made while the host is still heard goes with the next step; one made in a silence of 2 s or more is not kept, as before: a door opened by a press of ten seconds ago would surprise.
- **D11. A landing starts afresh.** Steps still on their way when the host sets the party down were made on the raft's deck, up to two seconds of them after a cut, and the host would walk them on the beach, or off it. Both leave out 150 numbers when the player lands. A client never has more than 150 steps untold, so whatever is older is refused, however late the client hears that it landed; whatever is newer is taken, and there is nothing more to say in the message. Until it hears it, its player stands still. If it never does, it gives those steps up after 10 s and goes on from where the host has its player: a fault should not leave anybody standing for good. The 10 s count only while the host says that it hears this player (`net_silent`). When only the way there is dead, giving up would throw them back for nothing: they stand, the notice stays, and every step is taken when the way is back.
- **D12. What the host has already costs it nothing.** Every message says again what is not acknowledged, so most of what comes is known. The host reads the numbers first and makes something only of the new ones; a game that sends the same thing a thousand times a second no longer costs a thousand times 150 objects.

## References

- **Brogue CE** (`Recordings.c`, `recordKeystroke`, `recordNumber`, `playbackKeyDown`): a run is its keys, stored small and played again in order. Borrowed: the walk is told as what was pressed, and the host plays it whole; a place is never told.
- **DCSS**, the web version (`tileweb.cc`, `_update_int`): only what changed is written. Borrowed in D1: a run is written when it changes.
- **Shattered Pixel Dungeon**: one player on one machine, nothing travels. `CharSprite.move` walks the sprite cell by cell however fast the hero goes. Same idea as D6: they are seen to go there.
- **Don't Starve Together** (Klei's "Network and Performance Troubleshooting Guide"; `docs/REFERENCE_DST.md`): with prediction on, the player may stand a little off from where the server has them and is set right. Rejected for a cut: here the steps are kept and played.
