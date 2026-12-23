# Design

## D1. A rope beside the raft, not a lower refusal line
The refusal line (`CrossingTuning.launch_refuse_below`, 30) is right everywhere else: other islands have rope. Lowering it on the bar would send the player off on a raft that breaks. Finishing the mend for them would take away the one thing there is to do. One rope makes true what the goal row already says.

`la-soga-del-banco` looked at this case and left it, because "The tide takes the bar" sends a loose raft off with everyone at the last step. That stays as the last way out. As the only way out it is a wait of up to six minutes for a raft that sinks, while the screen asks for a mend nobody can make.

## D2. Only when it is needed
The kit is laid only beside a raft from 1 to 29. A rope on every bar would be gathered by those who need none, which is why `la-soga-del-banco` rejected it. It is laid whether or not somebody brought rope: a second rope is worth little there, and reading four bags to save one is a rule nobody would guess.

It lies on the nearest land to the raft, by the cells the salvage already uses, and is counted among what the landing brought, so a run left there and gone on with lays it once.

## D3. Reference games
- Shattered Pixel Dungeon, `Dungeon.posNeeded()`: what a run cannot do without is placed, not left to luck. Borrowed as the idea.
- Brogue CE, the item library and vault blueprints with `MF_ADOPT_ITEM`: the key to a locked place is always reachable on the same level. Same idea: the place that asks for a mend holds the mend.
- DCSS: the stairs out of a level never ask for an item found by luck. Same idea.
- Don't Starve Together (wiki: Boat, Boat Patch): a leak is patched with what the player carried, and with none the boat sinks. Rejected here: at sea in that game there is time to come back from it, and our last bar is the end of the run.

## Measured
Careful bot, alone, three sets of seas, 40 seeds each. A raft lands on the last bar under 30 in 27 of those 120 runs, more often than the traced runs showed; most of those players carry a rope of their own. The same 27 runs played again with the rope: 20 landings where there were 19. So it opens the dead end and leaves the win rate where it was.
