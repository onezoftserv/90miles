# Proposal: trade

## Why

Ramón swaps two driftwood for rope and a meal, once, and that is all a person can do for the party. A run finds plenty it cannot eat or build with, and nothing to spend it on. Trade gives every thing a worth and gives three people on three islands a reason to be walked to: what you carry buys rope, line or a favour.

## What changes

- **Every item has a trade value.** `ItemData.trade_value` (additive; 0 = "use the category's"). `npc_trade_values.tres` holds one value per item category, so food and junk both count without touching sixty files. An item a player cannot pick up, or one whose nature is still hidden, is worth nothing.
- **Two junk items worth more than they look:** chavitos (`cuc_coin`) and a libreta de abastecimiento (`ration_book`). They do nothing but trade.
- **Traders are data.** A standing NPC with a file `npc_trader_<id>.tres` trades: Ramón (island 3: rope, fishing line), Mirta (island 4: a line spool, a lure, a hot plate) and Tito (island 6: rope, cloth, nails, a sip of coffee). Mirta and Tito are new handwritten NPCs, es + en.
- **A small trade panel** (HUD window kit) opens for the player who finished talking to a trader. It lists the offers and their price in units of what the player holds out. Choosing a row is an ask to the host; the host reads the hand from its own copy, takes the units, hands over the goods or applies the favour, and answers that player alone in the trader's own words.
- **Wariness.** Each trader starts the run wary (data), and a wary trader's prices are dearer. Holding out a gift (the panel's last row: one unit, for nothing) calms him by its worth; doing the NPC's own favour calms him fully.

## Scope note: there is no group hostility yet

The brief asked for a gift to calm a wary *group* if NPC groups carry a hostility value. They do not: NPCs stand alone, cannot be harmed and never attack. So wariness lives on each trader and only moves his prices. When a change adds groups of people who can turn on the party, the same value and the same gift rule are where it should start.

## Solo

Everything here is one player's: the panel, the hold, the gift. The ask is a local call offline. No rule needs a teammate. In co-op wariness and stock are the party's (one trader, one mood).

## Calls made without the owner

1. Prices are paid in **one kind of item**, the one in hand, rounded up, no change given. No basket, no currency.
2. **Stock is small** (Ramón: 3 rope, 1 line) so trade cannot replace scavenging.
3. Chavitos and the ration book only come out of the domino boxes (candado-de-domino) for now.
4. Names: Mirta and Tito are invented people. No real person, brand or song is named.
