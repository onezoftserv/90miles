## Context

`IslandHistory.next_index` gives an off-graph layout the current number. `BotellaKeeper` already compares the layout beside the number (`wreck_layout`); `NpcKeeper`, `DominoKeeper` and `ConsignaKeeper` did not. `TradeKeeper._decide` took the units and then applied the effect, and nothing read `Oficio.lend`'s answer. `PatrolRoute` refused a captive in `spot` but not in `_tick_chase` or `_watch_water`.

## Decisions

- **D1. The layout beside the number.** Each placement carries the layout id and `NpcKeeper.stands_here` compares both, as the bottle's wreck does (an empty id is any). The box and the slogans are also never placed on an off-graph island. Rejected: clearing the placements on each load, which loses the box's and the slogans' state and races the host's message to a client. Slogans kept under the same number for another layout are picked anew.
- **D2. Refuse first, on the host.** `TradeKeeper.gives_nothing` is true for a favour whose every effect teaches or lends the buyer what they know for good; the host answers `KNOWN` before taking, and the panel asks the same function, on what its own peer already hears of its recipes. `trade_known` is kept out of `ANSWER_STATES`: only a trader who teaches needs the line.
- **D3. Both ways into a chase.** `_tick_chase` ends one on a captive, and `_watch_water` skips a captive. The first alone was not enough: the water rule started the chase again in the same tick.
- **Left alone:** the meter favours (Tito's coffee, Fefa's lemonade, Mirta's plate) can still be bought with the meter full. That is eating while full, not a favour that can never give.

## References

- None: each only restores a rule already written (island-generation "The domino lock", npcs-dialogue "Traders" and "Paying with what you hold out", guardacostas-stealth "Boat chase at sea"), so no reference game was studied.
