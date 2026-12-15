# Design: el-hocico

## References

- **Don't Starve Together** (wiki "Shark" and "Combat"; mirror `brains/sharkbrain.lua`, `components/combat.lua` `GetAttacked`): a sea creature that can be fought off; attacks have a windup the player learns to punish. Borrowed: a hit in the windup cancels the attack. Rejected: a health race (the shark keeps its 60 health).
- **Brogue CE** `Combat.c` `attack()` and `MA_AVOID_CORRIDORS`/fleeing monsters (`monsterFleesFrom`): a monster that breaks off when hurt. Borrowed: it breaks off and keeps away.
- **Shattered Pixel Dungeon** `actors/mobs/Mob.java` `aggro` and `Terror` buff: a struck mob can be made to flee for a time. Borrowed: flee for a fixed time.
- **DCSS** `mon-behv.cc` (`MONS_SHARK` blood frenzy, `behaviour_event` `ME_SCARE`): scaring a monster makes it flee. Borrowed: the scare is an event on the hit.

## Decisions

- The rule lives in `PatrolCircleStrike` and reads data, so the counter (which weapon, how long) is the creature's, not code. The tiger keeps its own `on_struck` (any weapon in its tell, 120 s).
- LEAVE already swims away from its target and ends in PATROL; the striker is put on the ignore list for the same seconds so it does not come straight back.
