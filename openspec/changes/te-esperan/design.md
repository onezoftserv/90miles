# Design

## Reference games

- Shattered Pixel Dungeon (`Hero.rest`), Brogue CE (`autoRest` in `Time.c`) and DCSS (`interrupt_activity` in `delay.cc`) have one player: a rest never waits for anybody. Nothing to borrow for the party's side.
- Don't Starve Together (wiki "Tent", known from earlier study; the wiki was not reachable for this change): each player sleeps for themselves and the night keeps its pace. Rejected in `rest-and-sleep`, where everyone sleeps or nobody is hurried, so here the party has to be told.

## Decisions

- **D1. The hint row, not a notice.** It stands as long as friends lie there and goes when they get up. A notice would pass while its reader was busy.
- **D2. A siesta asks nothing.** One friend resting for energy at noon is not waiting for anybody. A player who can lie down where they stand still reads the count; one who cannot is left alone.
- **D3. One name.** With one player up, the sleepers read who. With more, the count says enough.
- **D4. Not automatic.** Hurrying time while someone still works would run their thirst six times faster without their say.
- **D5. The dominoes table keeps its own words.** Its players are awake, so their rows say nothing.
