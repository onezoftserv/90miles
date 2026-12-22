# Design

## Reference games

- Shattered Pixel Dungeon, Brogue CE and DCSS (`reference/`): nothing to borrow. The first two have one player and no names. DCSS keeps a name unique per account on its server; there are no accounts here, so only the party has to be told apart. `reference/` was not read again for this.
- Don't Starve Together: each player shows their platform name, and two can be alike. Rejected: there the character on screen tells people apart, and here the default name is shared by everybody who skipped the question.

## Decisions

- **The host decides**, when it answers a join, so every peer reads the same roster. The player's own settings keep the name as typed.
- **Exact match only.** "Ana" and "ana" can be told apart on screen.
- **A player who comes back** keeps the name they had: a reclaimed body carries its roster entry.
- **The number fits**: the name is cut so that name and number stay within 16 characters.
- **The length travels with the sky.** It is one number in a message that already goes out on a timer, so a client that loaded slowly is corrected within one resync. It is not sent with the summary, since every peer notices the end by itself.

## Risks

- Between the last resync and the end the two clocks run on their own; the difference is a few milliseconds.
