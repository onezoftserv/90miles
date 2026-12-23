# Proposal: sin-gasolina

## Why
In co-op, a player the shore squad rows away while a friend is still free sits out until the party lands on the next island. In twelve four-player bot runs that was 36 waits of more than a minute, typically 5 to 10 minutes and once 22. A friend who died can at least walk about as a crab; this one can only watch. It is the longest stretch of the game with nothing to do, and it falls on whoever was unlucky first.

A swimmer the boat hauls aboard has it worse: nobody can free them there, and they sit aboard, thirst running, until the boat's lap is over, up to 100 s, before they are even counted as taken.

## What Changes
- A swimmer hauled aboard is taken 10 s later, with a friend still free, instead of when the boat next leaves sight.
- A minute after they are rowed away, Rodríguez has no gas for the transfer: he sets them ashore again where the party landed, with the empty bag he left them having drunk, and with a jabita from the station's cook (two milordos and a compote) the first time on each island.
- He does it only with a friend on their feet on the island, no squad out and no raid. If the party leaves first, they land with it, as before.
- Their screen counts the time. The others read that they were taken, and everybody reads a joke when they are back.

## Capabilities

### Modified Capabilities
- `guardacostas-stealth`: "Taken captives", "Boat chase at sea".

## Impact
`game/scripts/stealth/sin_gasolina.gd` and its tuning, `IslandTravel` (where they are set down), one HUD line (`TakenWait`), tests, docs. Whole-party captures, the capture scene and riders rammed at sea are untouched. Solo: a lone captive is the whole party, so nobody is ever rowed away.
