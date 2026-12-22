# Design: la-balsa-de-los-que-quedan

## References

Shattered Pixel Dungeon, Brogue CE and DCSS are single player and have nobody to leave behind; their clones were not available in this session. From the first two comes the known idea that a level always holds what is needed to leave it, whatever was spent. Don't Starve Together (wiki page "Regrowth"; `docs/REFERENCE_DST.md` "Resource regrowth"): basic supplies are refilled so a late or poor player is not locked out. Borrowed: a refill of the basics. Rejected: its timers, because an island is a short stop.

## Decisions

1. **Same cells, same walk.** The materials come back where the island first laid them, so the second raft costs the same gathering as the first. A pile at the site was rejected: leaving in turns would become the cheap way off.
2. **Only what is missing.** What still lies there and what the ones who stay carry count, so a party with spare materials gets nothing.
3. **The site counts who is here.** Players at sea or waiting do not build. A player who leaves by another route while a raft is half built makes it cheaper, which is right: it carries one fewer.
4. **The last bar brings nothing.** It never laid a raft; the party's own is the way off, and the last tide takes everyone on it (las-noventa-millas).
5. **Every peer works out its own line** from the same layout and departures. Nothing is sent.
