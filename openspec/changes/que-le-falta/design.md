# Design

## D1. The words the ways out already have
`RouteRefusal` has a line for a missing item ("Te falta: %s.") and one for a weather. The use button reads the same two, so a player learns one form, and no new line is written for them.

## D2. Every group, not the first
Salt keeps three kinds of catch, and the drum fills a lamp or makes a torch. Naming only the first would be false for the others. `MissingForUse` gives one group for each use that waits only for things from the bag, joined by "o"; what is already carried is left out.

## D3. The manual: the look to one, the pages to all
The host tells whoever looked (`receive_look`). A page is found for the whole party, and each peer already hears the count, so each says its own line from it: nothing more is sent.

## D4. The key says where it takes you
The verb of a use comes from its kind of action, which is right for a lamp and wrong for a way off. A use with a START_ROUTE effect reads its route's own line (`go_<route>`), and `time_s` makes it a hold: data only, and the "hold it" notice for a tap is already there.

## D5. The bar reads on while its boss rests
`IslandRest` stops the creatures of an island nobody is on, and the bar is the boss's child, so it froze as it was. It now always runs, and asks the session whether this player is off the island. The boss music follows the bar.

## Alternatives
- A box that asks "are you sure" before the swim: rejected, no other way off has one.
- A list of needs on the item's line above the bag: rejected, the item's card has it, and the line is for the verb.
- Arrows to the pages: rejected, looking for them is the game.

## Reference games
- DCSS says which kind of thing is missing when a command finds none (`no_selectables_message` in `invent.cc`), never a plain "no". Borrowed as an idea.
- Shattered Pixel Dungeon does the same for its resin (`ArcaneResin`, the "not_enough" line). Borrowed: the refusal names the thing.
- Brogue CE: nothing to borrow here, its items do not combine.
- Don't Starve Together (wiki, "Crafting", "DST"): things are combined in a menu, which asks for the materials and for the recipe to be unlocked. Nothing borrowed: our bench has its list already, and the wiki does not say how a lack is worded.

## Alone and together
The same for a player alone. With friends, each reads it in their own language.
