# Design: no-te-cabe

## Decisions

**D1. Before the press, in the prompt.** The player looks at the thing, not at the notice row, and the answer costs nothing until they act on it. Rejected: a line after the press (`HudNotice`): the host would have to tell each client that nothing happened, and the row is where the raft, the fork and the storm speak.

**D2. The thing says what it would give.** `Interactable.bag_item(by)` is one question with one answer per kind, and the prompt asks `Inventory.room_for` the way `add` does. A chest, a cache or a pile that the prompt does not name (`hides_contents`) stays unnamed, and what gives several things and lays the rest on the ground refuses nothing.

**D3. Two reasons, one remedy.** The slots and the weight are different problems (a coconut fits a stack, a drum never will), so the row says which. "Suelta algo" is the way out of both.

**D4. A cup drunk is a cup drawn.** The well's bucket goes down, the pit loses one of its twenty, the catcher one of its own. The gain is the cup's own first use, through the same effects, so tuning a cup tunes the sip. Whoever is not thirsty wastes none.

**D5. Never harm by accident.** Only a use that does nothing but fill a meter, with no condition, is taken on the spot. The pool's water can poison, so its row is the plain one.

## Reference games

- **Shattered Pixel Dungeon** (`Dewdrop.doPickUp`, `consumeDew`): dew goes in the waterskin, and with the waterskin full it heals the hero where they stand. Borrowed: water that does not fit is drunk. `Hero.actPickUp` ("you can't have") names the item it could not take. Borrowed: never silence.
- **Brogue CE** (`Items.c`, `pickUpItemAt`): "Your pack is too full to pick up...". Borrowed: the reason; rejected: only after the step.
- **DCSS** (`items.cc`: "You can't carry that many items."): the same line for any item. Rejected: one line for two causes.
- **Don't Starve Together** (wiki, *Inventory*): what does not fit stays on the ground and the character says so. Borrowed: it stays; rejected: having to press to find out.

## Risks

- One more row over a prompt in the busiest corners. It shows only while the bag has no room, and it steps away with the rest while the hands are at work.
