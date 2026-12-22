# Design: lo-mismo-pa-todos

## References

The three roguelikes are single player, so none has a second view to keep in step, and their clones were not available in this session. From them comes only the known idea that a level is a function of its seed (DCSS, Brogue CE). Don't Starve Together (wiki page "Dedicated Server"): the server simulates and clients draw what it sends. Borrowed for the candle. Rejected for the boat: its place is worked out on each peer between messages (guardacostas-stealth decision 10), so what it is worked out from must be the same.

## Decisions

1. **The tide's copy names the ground it covers.** `GridTerrain.built` is null on the built ground and set on `TideKeeper.live`. `PatrolLoop.build` reads the built one. Building the loop again at each turn of the tide was rejected: the boat would jump, and peers turn the tide on different frames.
2. **The candle is one message**, sent to the peers in the run and again in `_send_all` for a joiner. Reading it from the players' synced promise was rejected: a promise made on an earlier island would light this one's candle.
3. **The lights' keeper joins `SESSION_NODES`.** It already clears itself on `island_travel_requested`.

## Solo

All three hold offline with 1 player: the loop and the keeper are the same code, and the candle needs no message.
