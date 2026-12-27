## Context

`RestKeeper` runs on the host. While every living player on the island rests, the whole simulation runs `sleep_rate` (20) times faster, and it already wakes a sleeper for what would hurt them unseen: a hit, their own empty thirst, a raid, a fire that burns low with wood in the bag. `CompanionVitals` drains a companion by the same clock.

## Reference games

- **DCSS**: borrowed. A rest is a delay that things interrupt, and one of the interrupts is for a friend: `activity_interrupt::ally_attacked`, raised in `monster.cc`, `mon-behv.cc` and `cloud.cc` when an ally is hurt, and listed in `initfile.cc` among what stops a rest by default. The player is told what happened and may simply press rest again. That is this change's shape.
- **Shattered Pixel Dungeon**: borrowed in part. `Hero.resting` is set back to false by whatever the hero would want to act on (`Hero.interrupt`, and `Regeneration`, `WellFed` when there is nothing left to wait for). Its allies have no thirst, so nothing there wakes the hero for them.
- **Brogue CE**: borrowed in part. `Time.c` sets `rogue.disturbed` with every message worth reading, `handleHealthAlerts` warns at fixed shares of health, once each on the way down. That is why there are two warnings and no more: dry, and close to dying.
- **Don't Starve Together** (wiki: Sleeping, Followers): rejected as a model. A tent skips the night at once and the followers pay nothing for it. Here what the companions drink is part of the crossing's sums, so it stays, and it is told.

## Decisions

1. **Only while everybody's eyes are closed.** With a friend up, or an eye open, or at the dominoes table, the badges are on screen and say it already.
2. **Told once, then sleep on.** There may be no water to give. A bed that throws you out every second would only be a punishment, and refusing the bed would take the night's energy from somebody who needs it to go and look for water. `_mate_told` keeps the worst that was told of each; a trouble that ends is forgotten, so it is told again if it comes back.
3. **Thirst at zero, not at the "Tiene sed" line.** The badge says "Tiene sed" from 30 on, awake, and a companion at 30 with a dry flask is fine till morning. At zero its health starts to go and there are 200 s left at the ordinary pace: time to do something.
4. **Hunger alone wakes nobody.** It takes 0.1 a second, thirty points in a whole night. It counts once the companion is close to dying.
5. **The badge's own line for "'Tá mal"** (`health_need_at`) is what counts as close to dying, so the two never disagree.
6. **The name travels.** The host tells the client which companion (`receive_mate`) right before the line; a client's own copy of the companions' meters may be a moment behind.
7. **The last line laughs** (reirse-de-to): the fact first, then Saint Peter, who gets the whole story.

## Risks

- Three wakings in one night at the very most for each companion, and only for somebody who sleeps on knowing it.
