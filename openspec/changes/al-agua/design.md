## Reference games

- **Don't Starve Together** (wiki: "Overheating", in `docs/REFERENCE_DST.md`): shade helps, and wetness pushes the heat the other way. Borrowed: water is a full answer to heat, so the character may send you there. Rejected: a warning that says only that it is hot.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has body heat. Nothing borrowed.

## Decisions

- **Asked of the ground, not of the island's name.** `TerrainQuery.has_shade` looks for any cell `is_shaded` accepts, the same rule the sun uses. A roof put up on the bar brings the usual lines back.
- **A second set of lines beside the first** (`<key>_no_shade`), in the same file. A speaker with no such set, as El Recomendado with his slogans, keeps their own words.
- **Asked only when a line is about to be said**, so nothing is searched each frame.
- **The tide window asks whether this player has left.** In co-op whoever is still ashore keeps it.
- **Solo.** Both are each player's own; alone nothing differs.
