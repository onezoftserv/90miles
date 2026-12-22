# Design

`InteractionPicker.pick` sorts by whether the press would do anything for the bag, then by priority, then by distance. "Would do" is `BagRoom.row_key`, the same rule that writes the row: empty, or the sip, which is something. Only a player's pick asks it.

It comes before priority because a high priority exists to win a useful press. A raft job, a teammate to revive or a palm with nothing on it are not touched: only what goes in the bag can fail to fit.

Rejected:
- A lower priority for things on the ground. With room in the bag, the nearest thing is the right one.
- Moving that log out of the site. Anything dropped there does the same, and people drop things at the raft.

## Reference games
- Shattered Pixel Dungeon, `Hero.handle` (`Hero.java`): one tap picks the action by what is in the cell, and a heap you cannot take still tells you so in `Hero.actPickUp`. Borrowed: keep the reason, when it is the only thing there.
- Brogue CE, `pickUpItemAt` (`Items.c`): "your pack is too full to pick up", and the step goes on. Borrowed: a full pack never stops the rest.
- DCSS, `pickup_single_item` (`items.cc`): what does not fit is said and skipped.
- Don't Starve Together (wiki: Controls): the action button goes to the nearest thing that can be acted on. Same rule.
