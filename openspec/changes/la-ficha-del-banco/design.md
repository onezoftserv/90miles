## Reference games

- **Don't Starve Together** (wiki: Crafting): the menu shows a sentence for the thing under the cursor beside its ingredients. Borrowed: words beside the price, before making.
- **Shattered Pixel Dungeon** (`WndInfoItem`): what an item is comes in a window with its full words. Borrowed: whole sentences, no cutting. Rejected: a window that must be opened; here it follows the highlight.
- **DCSS** (`describe.cc`) and **Brogue CE** (`Items.c`, `itemDetails`): a description for everything one can pick. Borrowed: the rule that nothing offered is without words, held by a test.

## Decisions

- **At the list's right, foot level with it, growing upward.** The list itself is full. At the usual letter size the longest words stay under the player, who stands at the picture's centre.
- **Always there while the list is open**: no button to learn.
- **The raft's list too.** Its first detail line gives the number (`pa-que-sirve`); the words give the rest, such as furling the sail before a squall.
- **Its own small control** (`RecipeNote`), so the list's rows and room do not change.
- **Solo.** Drawing only, on the player's own screen.
