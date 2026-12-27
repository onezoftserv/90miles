## Context

`a-solas` D4: "Alone is nobody else in the run, alive or dead." The code asked it of the bodies in the island's group, and a body leaves that group when its player has been gone for 90 seconds (coop-networking "Disconnect handling").

## Decisions

1. **The run remembers, on the host.** `CoopSession.had_company` goes up when anybody but the host gets a body, and never down in that session. The host runs everybody's meters, so no peer has to be told. A guest is never alone: the host's body is always there.
2. **A kept run says it.** Its players who are away and the names of those who are gone are in the file already, but not a friend whose game could not be told apart (two windows of one copy), so the word itself is kept. A group's run in which nobody else ever played stays a run alone.
3. **A friend who looks in for a minute makes the run a party's.** Their coming in already changes what the next island holds. Counting minutes would give a rule nobody could guess, and the numbers say that a party is not the easier way to land (`a-solas`, "Measured").

## Reference games

From our own notes (`docs/REFERENCE_DST.md`) and from memory; their sources are not in this checkout.

- **Don't Starve Together** (wiki: *Hunger*): one pace however many are left, and a player who leaves takes nothing from the others. Borrowed: who is left pays what they paid.
- **Shattered Pixel Dungeon** (`Hunger.java`), **Brogue CE** (`playerTurnEnded` in `Time.c`), **DCSS** (no hunger any more): one player only, so nothing to borrow here.
