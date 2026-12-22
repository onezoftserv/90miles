## Context

`RestKeeper` already runs the host's simulation at `sleep_rate` while everyone sleeps at night or in the family's bed. `LaunchSight.waits_for_dark` already decides whether the day forbids a launch.

## Reference games

- Brogue CE (`autoRest` in `Time.c`): one key rests many turns and stops when something disturbs you. Borrowed: one press, stopped by any disturbance.
- DCSS (`interrupt_activity` in `delay.cc`): a rest is broken by a list of named causes. Borrowed: each cause has its own line.
- Shattered Pixel Dungeon (`Hero.rest`, `Hero.interrupt`): resting costs hunger as any turn does. Borrowed: the wait is not free, it costs what the time costs.
- Don't Starve Together (wiki "Siesta Lean-to"): a structure to sleep through the day. Rejected: another thing to build to skip a wait we impose; the shade is enough.

## Decisions

- **D1. Only while the raft waits.** The wait is offered exactly while the goal row says "Espera la noche". A stray press on a morning with work to do still says it is no time to sleep.
- **D2. No reward.** The siesta keeps its energy and its hours, and comes first in them. The wait gives nothing, so it is never a better use of time than work; it only makes dead time short.
- **D3. The same seconds.** Nothing is skipped: the pace is the night's one switch. Thirst, hunger, patrols, raids and weather are the same as standing there.
- **D4. Shade.** Lying in the sun with closed eyes would burn a player who cannot see it.
- **D5. Woken at thirst 20.** At six times the pace an empty thirst would come and hurt within seconds of the first warning.
- **D6. Everyone rests, or nobody is hurried.** The co-op rule of the night holds.

## Risks

The nearest shade can be 40 tiles from the raft on island 2. The hint says so at the raft, the walk is 10 s, and a pit dug with the shovel-oar is shade too.
