## Context

Five readers took the rules by subject, each requirement with its scenarios against the code and the data; two more tried to refute every find. The finds, and which side lost, are in the project's files (`promises/`).

## Decisions

- **D1. The rule wins unless a later change decided otherwise.** Where a change, a review or a comment shows that the game's way was chosen, the rule was rewritten and the game left alone. A cave that doubles a noise is one of these: the field is in the data and nobody reads it, and the review of 2026-12-22 left it so on purpose, since it would let the patrol hear farther.
- **D2. The flare hides from the boat, not from the chase.** `PatrolRoute._watch_water` asks `decoyed()` as `spot` does. A chase already begun goes on, for that function has always returned in one.
- **D3. Who was cut off has no hands.** `HandOver.can_receive` and `needier` ask `net_dropped`, which every peer is told. A throw asks the same function.
- **D4. Called as a chase begins.** A pinch calls the pack only if it starts a chase of that player, so one that was called calls nobody. A crab with its pinches given answers no call; struck, it still calls its kind, as "Struck" says, though it wants no more of anybody itself.
- **D5. The ropes of the one raft.** Debris that hits the shared raft goes through `ropes.take`, as a wave's blow does. Boards have no ropes.
- **D6. The companions of the boat that towed.** A towed raft has no riders of its own, so its landing asks for the riders of the crossings that brought it.
- **D7. A piece taken, not a piece laid.** The flag is set as somebody takes it. Counting from when it was laid would lose for the whole run a piece that nobody had found before the capture.
- **D8. The grey sky and the charger only.** The condition "the weather is clear" is shared by the mirror and by Caridad's charts, and stays. The charger asks for the sky itself, as the still and the rack do, and says the line it had for having no sun.
- **D9. The cay's raft is for one.** An island off the journey has the same materials for any party ("never scaled", `coop-networking`), and its raft now asks for no more than that. The sea, when somebody leaves the cay with wood in the bag, counts the same raft. Who goes for what is still dealt to the whole party, and a friend who comes back is told it. A second person finds the wood they need there, or they all ride one raft.
- **Solo.** `test_lo_que_dice_la_regla_solo.gd` has each of them with exactly 1 player, offline, but for the three that need a second one, which it makes in the same process; `test_bengala.gd` has the swimmer and `test_el_entierro_solo.gd` the cay.

## Reference games

- **Don't Starve Together**: a player who disconnects leaves no body behind, so nobody can feed it. Our body stays 90 s so that they may come back to it, and so it has to be said that it takes nothing.
- **Brogue CE** and **DCSS**: a shout wakes and calls whoever hears it, and those who come do not shout again for the same quarry. Same idea as D4.
- **Shattered Pixel Dungeon**: a quest's item is dropped once a run, and the run remembers it. Same idea as D7.

From memory: no source or wiki page was read again for this one.

## Risks

- D4 makes a beach full of crabs milder. That is what the numbers of `creature-tells` were chosen for (a call brings two); the run bot's tests are run again.
- D9 makes the cay's raft cheaper for a party. Without it a party that had brought no wood was stuck there.
