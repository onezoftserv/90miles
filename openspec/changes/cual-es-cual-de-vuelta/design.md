# Design: cual-es-cual-de-vuelta

What `cual-es-cual` decided stands (its D1 to D13, in the archive). This is what its second reading adds.

## Decisions
- **D1, who goes before whom for a place.** Whoever has been here tonight, or belongs to the trip being gone on with, goes before the friends of other evenings, both when a place is given back and when one is kept free (`looks_away`, `looks_before`). "Otra vez" opens a new session, so it is handed the places of those who are away as well as of those who are here.
- **D2, a place is written as somebody enters the run and not as it ends.** A closed window, or a phone that lets the game go, tells nobody. Whoever only looked into the lobby is not kept.
- **D3, a kept trip keeps the look its host picked, not the one dealt.** What was dealt was dealt because of who was there, and another evening others may be. Its own rows deal places first, and then the other evenings'.
- **D4, what is hard to see is asked of the screen.** `HardToSee`, the fog and the night ask for whoever the camera follows. Whoever waits on the next shore while friends cross by night sees them in the sea's night, half as dark, and not in the island's.
- **D5, whoever turns up at sea takes the spot of the row that is furthest from everybody**, because the rest have moved. The companions' seats go out from 24 and 22 px to 28 and 29, looked at on all nine vessels: beside a full raft half of the first two and nearly all of the second two were hidden.
- **D6, one order for every list.** `CoopSession.peers_by_place` is the crew list's, the lobby's, the legend's and that of whom the dead watch, so "the next one" is the same friend for all.
- **D7, a name too long for the legend loses its middle**: "Maria…Lo" and "Maria…Lu".

## Reference games
Nothing new is taken; `cual-es-cual` has what was looked at. Don't Starve Together (our notes in `docs/REFERENCE_DST.md`) binds a player's figure to their account and not to their connection, which is what D1 to D3 finish here.

## What is left as it is
- Whoever is in a run keeps the look they began it with, also when a friend joins later who picked that hair. A body does not change in mid-trip.
- In the lobby the rest close ranks when a friend leaves, and open them when the friend is back: the clothes are what tells them, and an empty place in the middle of the raft would read as one more to fill.
