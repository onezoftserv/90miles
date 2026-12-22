# Design: lo-que-ya-llevaba

## References

Shattered Pixel Dungeon, Brogue CE and DCSS are single player; a save holds what the hero has done on the hero, so loading one costs and repays nothing. Their clones were not available in this session, so no file is cited. Don't Starve Together (wiki page "Dedicated Server"): a player who comes back is the same survivor, with what they had. Borrowed: coming back is not a new player. Rejected: moving these books onto the player's body, which would put rest, reading, radio and inspector state in `PlayerBody`; the session already says who became whom.

## Decisions

1. **Each keeper moves its own book on `CoopSession.player_rebound`**, as the crossing, the companions and the routes do. `PeerBook.move` and `PeerBook.rename` are the two lines they would each repeat.
2. **A sleeper who drops still gets up** (la-vuelta: their 90 s are real seconds). What they slept is kept, so they lie down again and go on.
3. **A table of dominoes is not kept.** The drop ends the game for everyone, as leaving it does.
4. **The ended crossings are renamed on every peer**, since `IslandTravel` holds them on every peer.

## Left as they are

- `CoopSession._pintas`, `NpcChoices._offered` and `LightKeeper._facing` keep an entry under the old id. The first is only read at a join, an old offer is no longer on anybody's screen, and the light's facing is written again at once.
- The stop of an inspector: he has nobody to inspect while the player is away, and halts them again if they still carry it.
- The machete's wear between two cells cut (under one use of the tool).
- Between the host's answer and the returned client's first move its body stood unplayed for 92 to 155 ms on one machine; no protection was added for it.
