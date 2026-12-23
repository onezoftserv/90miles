## Reference games

`reference/` is not cloned where this was written and no page of the Don't Starve Together wiki was opened. The rule is our own, made of two the game already has: the button that sets a stack down on land, and what the sea does with an item that slips from a falling rider's hand.

## Decisions

- **Over the side, not on the deck.** Things lying on a deck would need a place in the crossing's state, a way to pick them up under the paddles and ropes, and a rule for what a swell does with them. The sea already has all of that. It also keeps the choice honest: what one throws over is gone in 6 s.
- **The button works beside a mate.** On land the same button gives to whoever stands within a tile. A raft is so small that somebody nearly always does, and at sea nothing is given, so without this a crew could never make room.
- **A mate can fish it out.** So two riders can pass a thing through the water in the 6 s it floats. It costs both a hold and may be lost to a rock or a paddle that comes first; it seemed fun, not a hole.
- **Its place in line for the button.** An item that fell in comes before every other job, because it sinks. One thrown over on purpose comes after what the sea brings, a fish on the stern line included; otherwise the rope just thrown would take the press meant for the coconut. It comes before the lashing and the paddles: some of them are within reach from everywhere on the deck, and behind them it could be fished out for a second or two at most.
- **A row, not the press.** On land a thing with no room gives the press to anything else in reach, and says why only when it is alone. A rider is never alone with a coconut: a paddle or the lashing is always there. So aboard a deck the job that has the press says it for the coconut, for as long as the coconut is in reach, also under a paddle that is held. Ashore nothing changes: there one steps up to the thing and reads why.
- **The same line for every refusal at sea.** "En plena travesía no se puede." is what a rider in the water, one tied down, and one holding the knife read. A line for each would be read once in many runs.
- **The host asks the crossing.** The player asks its session's crossing by what it can do (`has_on_deck`), because naming the class in the player's script would load the crossing's scene with every player.

## Solo

One player offline does all of it alone; nothing waits for a mate.
