# Design

## The references

- **Shattered Pixel Dungeon, Brogue CE, DCSS.** Their healing items are potions, scrolls and wands, told apart by colour and shape; none needs a medical sign. Borrowed: the object says what it is. The bottle, the pill jar and the slip already read by their outline, so the cross is only an accent and its colour is free.
- **Don't Starve Together.** Healing Salve and Honey Poultice (wiki pages of those names) are a jar and a wrapped leaf, again with no emblem. Same idea.

## Decisions

- **D1. Green, not blue or gone.** A green cross is what pharmacies hang outside, so the icon still says medicine at 16 px. The green is the master palette's (55, 148, 110). The red stamp on the prescription stays: it is a square.
- **D2. The shapes stay.** Five pixels change in each of three files, and the manual's star goes from five pixels to eleven, in `tools/art/fixes/items/` and in the built copy, so the item art check still finds both alike.
- **D3. A test keeps it.** No item icon may hold a cross of red pixels with none of that red at its corners. The check found the manual's star, which nobody had noticed.
- **D4. Descriptions are reworded, not given a clean variant.** `description_es` has no `_soft` field and two words do not earn one.
- **D5. "¡Ñó!" stays.** It is already the clean form of the word, the way "shoot" is in English.
- **D6. The drowning line.** The rule of tone is to laugh at the trouble and never at a death. Excess baggage is the airport's joke, and the one who is laughed at is the scale.
