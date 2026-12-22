## Context

`letra-propia` made words about 40 % narrower, `el-tablero` drew the slots lit and dark, and `lo-justo` fitted what is said to its words. The windows a player opens still were lists of words in a box of one size.

## Reference games

- **Shattered Pixel Dungeon**: `ui/QuickRecipe.java` draws a recipe as slots, an arrow and a slot: an ingredient the hero has too little of goes down to 30 % and the arrow is bright only when all are there. Borrowed: things as pictures in slots, dim when short, and in the trade the arrow between what goes and what comes. Rejected: pictures alone; ours keep the count and the name, because nobody knows our items yet. `windows/IconTitle.java` opens every window about an item with its icon beside its title in the title's colour. Borrowed for the item card.
- **Brogue CE**: `Items.c` (`displayInventory`) lists the pack in one column as wide as its longest name, grays what can't be picked, and shows the pointed item's details in a box of its own beside the list. Borrowed: names in one column, details in another, so pointing never moves a name.
- **DCSS**: `shopping.cc` (`ShopEntry::get_text`) colours each ware by whether it can be paid now, alone or not at all; `describe.cc` (`show_description`) puts a thing's tile at the head of its window. Borrowed: the picture at the head. Rejected: five colours for a price; ours dims what can't be paid and says the price.
- **Don't Starve Together** (wiki pages "Crafting" and "Chest"): the pointed recipe slides out a card with its picture and its ingredients as pictures with have and need under them; a chest opens as a grid of slots. Borrowed: both, with our words beside. Rejected: tabs of icons; our lists are short enough for names.

## Decisions

1. **Two columns.** The names' column is as wide as the longest name in either language (122 px, 152 px large), measured by a test over every recipe. The rest is the picked recipe's. The two share no line, so all thirteen rows are names, and nothing moves under the pointer.
2. **A slot says it twice.** The strip taught that lit is carried and dark is missing; the same slot says it here, next to the count.
3. **The recipe's name goes when the column is full.** With the raft's head at its longest and large letters, a recipe with five lines has no room for its own name over them. Its row at the left already says it.
4. **As tall as what it says, foot where it was.** The windows keep their bottom edge at y 302 (290 with large letters) and grow upwards, so the keys are always in the same place.
5. **A bar, not only a colour.** The picked row lies on a blue bar, so it is found without telling yellow from white.
6. **The answers where the talk was.** The eye is at the bottom middle, on the card that has just closed. The answers open there with the same portrait.
7. **Quiet gray (`#9badb7`) for what is told.** The item's story, the raft's state and fittings. White is what to do, what it costs and what to mind.
8. **Pips, not digits.** The domino lock's code is told in words of faces, and a domino's face is its pips. The four faces stand in a row, the one in hand in the ring with an arrow over and under it.

## Risks

- Large letters: 304 px of window hold every recipe, offer, find and answer in both languages; the tests measure each one.
- A picture for each recipe is one more thing to give a new recipe. A test names the recipe that has none.
