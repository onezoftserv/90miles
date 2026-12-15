# Design: lo-que-se-pisa

## Decisions

- **Ants: venom, not burning.** The bestiary gives burning 10 s at 3 damage a second and −30% speed. No burning row or slow exists on the HUD or in movement, and 30 health for a misstep on the dune would cost more than the urchins (5 and bleeding). The ants give 2 damage and POISON draining 10 over 20 s: the "Envenenao" row, its icon and its cures already exist. Recorded as a change from the bestiary.
- **Where.** Ants on DUNE in the coast, reef and rock families; reefs that have no dune cells get none, so the coast cay is where a player first meets them. The ray only in reef shallows: not on the sandbar, which is the first island and teaches other things.
- **Shuffle.** The data's `CROUCHING` counter, read from `movement_state` (CROUCH or CRAWL), the same posture the hutía's notice reads.
- **Spared while on it.** A spare (sandals, a shuffle) lasted until the next bristle; with nothing to bristle it lasted forever, so a player who crouched in and then walked was never stung. Now a spare ends when the player steps off.

## Reference games

- Shattered Pixel Dungeon: visible floor traps that fire on whoever steps on them (`Trap.activate`, `PoisonDartTrap`). Borrowed again (as `los-erizos`): the hazard is seen, and stepping is the choice.
- Brogue CE: caustic and poison gas traps (`T_POISON_GAS_TRAP`); levitation or care avoids them. Borrowed: a careful posture avoids the hit.
- DCSS: shafts and needle traps (`trap_def::trigger`) skip a player who searches. Rejected: no searching here, only posture and gear.
- Don't Starve Together (wiki pages "Tooth Trap", "Bee Mine"): planted hazards that fire on contact. Ideas only.
