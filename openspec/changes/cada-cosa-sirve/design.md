# Design

## Reference games

- **Dungeon Crawl Stone Soup**, `item-name.cc` `is_useless_item()`: the game itself knows which items can do nothing for this character. Borrowed as a test, not as a grey name: here an item nobody can use is a mistake in the data.
- **Brogue CE**, `Items.c` `itemDetails()`: every item's text ends in what it does for you now. Borrowed: every card says what the thing is for.
- **Shattered Pixel Dungeon**, `Item.java` `energyVal()`: what you do not need turns into something you do. Borrowed in spirit for the ration book and the tire (a second use at hand); a general recycler is rejected, since scarcity is the game.
- **Don't Starve Together** (wiki, "Crafting" and "Filters"): some crafts need a station and some are made in hand. Borrowed: the tire is worked in hand because it is found where no bench is.

## Decisions

- **Give a use before removing.** Only the bait's second recipe is removed, since the other way needs no bench.
- **Cloth, not resin.** Cloth is found on the same islands as the tubes and the benches. Two tubes and a cloth for one tube is no gain over finding a tube.
- **The pill's odds are the design's own**, rolled on the host as any use.
- **One horn is enough** is data on the conch (`remainder_once`), so the caldero's tin and others keep theirs.
- **Left alone after looking**: chavitos, spark plug and hose, salt, the catcher kit, the caldero. Each has somebody or something that asks for it.

## Risks

- The run bot takes only what its rules need, so "never taken" (nails) means the bot has no rule for it, not that it is useless. Each item was judged by what reads it.
