# Design: el-mismo-final

## References

Shattered Pixel Dungeon, Brogue CE and DCSS have one player and one ending screen, so nothing to borrow; their clones were not available in this session. Don't Starve Together (wiki page "Dedicated Server"): the server owns the state and clients show it. Borrowed: what an ending is worked out from comes from the host.

## Decisions

1. **Say it when he asks, not at the end.** A client works out its card the moment its crossing's result arrives, so a word sent at the end would come late.
2. **One more value in the message that already carries where a companion is**, its fate and its riders. A joiner gets it the same way. Sending the whole companion state was rejected: clients need nothing else of it.
