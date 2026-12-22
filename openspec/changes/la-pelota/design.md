## Decisions

1. **The attack button throws it.** "Tirar" on the use button would need aiming; the swing already picks the nearest creature in reach, so a thrown weapon is a long reach that costs the ball.
2. **A throw that would hit nothing is not made.** The swing's miss rule already spends nothing, and a ball gone into the scrub for a wrong press is a chore.
3. **It lands on ground.** It rests at the first place a player can stand from the target back to the thrower. A ball sunk in deep water would make the sea's creatures a trap for the item. With no ground on the way (a swimmer far out) the hit lands and the ball stays in the hand.
4. **The same sneak rule as every weapon** (three times the damage on what has not seen you). It is the ball's best use, and it gives one blow: then somebody has to walk to it.
5. **A background's melee bonus does not count for a throw**; its THROWN_DAMAGE factor does.
6. **Not on a crossing.** Nobody swings aboard; the rule is untouched.
7. **Two rafts, not the mangrove hideout.** The hideout's stash is a can and a jug, and its spec says so.

## Reference games

- **Shattered Pixel Dungeon** (`MissileWeapon.java`, `rangedHit`, `rangedMiss`): a thrown weapon drops where it hit and wears out with use. *Borrowed*: it lies at the target's place. *Rejected*: wear, because the walk to it is the price.
- **Brogue CE** (`Items.c`, `throwItem`, `getQualifyingLocNear`): a thrown thing comes to rest on the nearest place that can hold it. *Borrowed*: never on ground nobody can reach.
- **DCSS** (`throw.cc`, `beam.cc`, `drop_item`): some ammunition breaks when thrown. *Rejected*: there is only one ball.
- **Don't Starve Together**: no page was read for this change; nothing borrowed.
