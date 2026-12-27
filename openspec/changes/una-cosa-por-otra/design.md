# Design

## Decisions
- **The rule is one line, `TradeRules.is_same`, read by the window and by the host.** The window needs no answer from the trader, so no trader needs a new line, and nothing new is sent.
- **The row stays.** A row that came and went with what is in hand would move the ones under it while the player looks at them. It is dimmed, as one that cannot be paid is.
- **A sold-out row still says that it is sold out**, for that stays true whatever is held.
- **The press is heard as a press**, since the trader says neither yes nor no.
- **A bundle counts too.** The item alone is compared. Two trades that gave a little are refused with the rest: two eggs gone bad for Mirta's two fresh ones, and three nails for a calm Tito's four. A rule with exceptions would be harder to read than what they are worth.
- **What the party does not know stays unknown.** The rule is skipped for an unknown plant, in the window and on the host: the row shows its price, and buying one names it, as it did.
- **The name gives way, never the number.** `TradePanel.fitted` cuts the item's name by what the row is too long.

## Solo
One offline player is the whole case: nobody else sees the window.

## Reference games
- Shattered Pixel Dungeon keeps selling and buying apart (`Shopkeeper`, `WndTradeItem`): a shop never takes an item for the same item, because gold stands between. Borrowed: the two sides of a deal are never the same thing.
- Brogue CE has no trade; its altars (`Items.c`, the cages) let one thing be taken and shut the rest. Nothing to borrow.
- DCSS shops (`shopping.cc`) sell for gold only and grey what cannot be paid. Borrowed: the row stays and is dimmed.
- Don't Starve Together (wiki: "Pig King"; `docs/REFERENCE_DST.md`, "A barter NPC in a village"): he refuses what he has no use for and gives it back. Borrowed: a refusal costs nothing.
