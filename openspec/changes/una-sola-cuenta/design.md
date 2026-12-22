# Design

## Reference games

- Shattered Pixel Dungeon, Brogue CE and DCSS (`reference/`): nothing to borrow, since each run has one player and one clock. `reference/` was not read again for this.
- Don't Starve Together: a player's summary counts the days that player survived. Rejected: there people come and go from a world that lasts; here the party makes one run, and the summary is the run's.

## Decisions

- **The length travels with the sky.** It is one number in a message that already goes out on a timer, so a client that loaded slowly is corrected within one resync. It is not sent with the summary, since every peer notices the end by itself.
- **Speech over names, always.** The bubble has a plate and lasts seconds; the name comes back when it closes. Moving the bubble up instead would leave its tail pointing at the tag.

## Risks

- Between the last resync and the end the two clocks run on their own; the difference is a few milliseconds, which can still round to two different seconds.
