# Proposal: ahi-te-va

## Why
In the first ten minutes friends spread out over the island to look for things, and what one finds another often needs. Handing it over means walking up until they touch, then back, so most of the time people do not bother and each keeps a bag of their own. What players ashore can do for each other in that stretch was the open end of the co-op review.

## What Changes
- The give key throws one unit to a friend up to 6 tiles away, in the way the player looks. Beside a friend it hands it over as before; with nobody that way it sets the stack down as before.
- A friend with free hands catches it. One who is busy with something, or asleep, gets it on the head: it lands at their feet and they complain.
- The thrower calls out. Six calls and six complaints, in Spanish and English.

## Capabilities

### Modified Capabilities
- `coop-networking`: "Throwing to a teammate".
- `inventory-hud`: "Throw key on the item line".

## Impact
`game/scripts/interaction/toss.gd` and its tuning, the bag strip's give key, `CoopSession.toss_for`, the pick-up's and the take's flight, floats, tests. Solo: nobody to throw to, and the key sets the stack down as it does today.
