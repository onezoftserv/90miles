## Why

The standing rules were read whole against the game again, this time some 800 of the older ones that decide play: meters and sleep, the crossing, routes, weather, the guards, the secret cay, co-op, creatures and crafting. 98 did not match. In 82 the game does what a later change decided and the old rule was left behind; those are corrected in the standing specs themselves. In 16 the rule was right and the game had it wrong; one of them, the words of the map's card, #742 has mended meanwhile (`lo-nunca-leido`). Most hide well, because they need two things at once.

- A flare that drew the patrol boat hid whoever was ashore, and not whoever was swimming.
- A friend whose line had dropped lay there and was still handed food, which went into a bag that nobody could open.
- A crab called its kind at every pinch, so one crab could bring many more than its two; and one that wanted no more of anybody took the place of a fresh one.
- The leak that a companion mends in so many seconds could be shut at once, if somebody else had shut the one before.
- The raft's ropes, pulled tight, held against every blow but the one from floating debris.
- A raft that came in tow was beached with no regard for Papo, who sat in the boat that towed it.
- In the family's bed the house sees to thirst and hunger, but not to what an oficio's *manía* takes of them.
- The solar charger charged under a norte's grey sky.
- Grapefruit was no fruit to the pot: two of them made two pots of *sancocho*.
- The secret cay asked a party of two for more wood than it holds; the sea could lay there the dead and the wreck of the bottle, on the one beach where nobody ever died, and a bottle fished out on the way to it spoke of a pole on its sand; a capture laid its map and its compass a second time; and a friend who had died did not come back when a release led there.
- A border guard's description said two seconds, and he needs one.

## What Changes

All of the above does what its rule says. No number changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `secret-cay`: new, "The cay asks for what it holds".
- `guardacostas-stealth`: "Previous island after capture".
- `island-generation`: "The bottle's wreck", "The funeral", "The raft's cost per head".
- `weather-daynight`: "The norte's grey sky".
- `survival-meters`: "A background's manía".
- `crafting-inventory`: "Dishes come from cook tags".
- `crossing`: "A companion who knows rafts", "No bottle before the buoy".
- `creatures-ai`: new, "A pack is called once".

The flare ("every spot is dropped"), the hand-over, the ropes and the come-back were already said as they are now.

## Impact

- Code: one condition or two in each of `PatrolRoute`, `HandOver`, `NightThief`, `Crossing`, `IslandTravel`, `Oficio`, `ItemUser`, `BotellaKeeper`, `Entierro`, `SandbarIsland`, `SecretHunt` and `SecretRun`; a row in `caldero.tres` and a word in `shore_soldier.tres`.
- The host decides all of it. Nothing new is sent. A piece taken sets a flag of the run, `secreto_<item>`, saved with the others; a run saved before has none, and lays a piece again once at most.
- Every one of them holds for one player, but for the friend whose line dropped, the friend who comes back and the raft for two, which need two.
