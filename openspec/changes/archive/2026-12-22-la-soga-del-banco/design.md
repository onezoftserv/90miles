# Design

## One call, no new rule
`SandbarIsland.lay_raftless_kit()` already puts the kit in through `BuildSite.put_in`, which keeps the larger of what is in and what is laid, and never passes what the recipe asks. Calling it after `salvage_raft` is the whole fix. The kit of every other chain is empty.

Rejected: rope on the bar (the bar is bare by design, and 2 ropes there would be seen and gathered by those who need none), and a bigger salvage everywhere (that is tuning, and the drop on the other islands is not a dead end: their reefs hold rope).

## Reference games
- Shattered Pixel Dungeon, `Level.create()` / `Dungeon.posNeeded()` / `souNeeded()`: what a run cannot do without is placed by the generator and not left to luck. Borrowed as the idea: the last island always holds what leaving takes.
- Brogue CE, `buildAMachine()` with key items ("MF_ADOPT_ITEM", "MF_NOT_IN_HALLWAY"): a locked vault's key is always reachable in the same level. Same idea.
- DCSS: branch exits are never gated on an item found by luck. Same idea.
- Don't Starve Together (wiki: Raft, Boat, Driftwood Log): a wrecked boat leaves some of its materials floating. We have that as the salvage; rejected as enough by itself, because DST's sea always has more driftwood and our last bar has nothing else.

## The bot
A walk into an unwalked block gets 10 s plus twice its walking time. Past that the block counts as walked. When every block is walked and something is still missing, it goes to the nearest 4-cell patch it never had in sight. `TideKeeper.advance_bar` is stepped with the other keepers, since the bot pauses the tree. Only the bot changes.

A raft that arrives on the bar at 1 to 29 is refused at launch and cannot be mended there either (a mend takes a rope). Left as it is: "The tide takes the bar" sends a loose raft off with everyone at the last step, which is its designed way out.
