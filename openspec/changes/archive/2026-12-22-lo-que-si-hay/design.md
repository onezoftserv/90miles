## Reference games

- **Shattered Pixel Dungeon** (`Ghost.Quest.spawn`, `Wandmaker.Quest.spawnRoom`): the quest giver and what it asks for are placed by the same roll, on the same floor. Borrowed: whoever asks has it nearby.
- **Brogue CE** (`BP_ADOPT_ITEM` blueprints in `Globals.c`, `buildAMachine` in `Architect.c`): a locked room is built only when its key can be placed. Borrowed: no ask without its answer.
- **DCSS**: nothing comparable. **Don't Starve Together** (wiki: *Pig King*, *Hermit Crab*): her tasks are all done on her own island. The same rule.

## Decisions

- **D1, read from the rules, no new field.** An NPC's rules already say where a favour's things are laid (`lays_for`). A favour laid for by one rule and not by the one standing him is not here.
- **D2, only favours asked in turn.** A first favour is always asked where its NPC stands (Caridad's drums are laid by her only rule).
- **D3, it stays payable.** Four traps carried from the first reef are still his.
- **D4, one aloe, laid as her deal is said.** Through `FavourLays`, so an island where nobody meets her keeps its loot. It makes her need reachable; no number of hers moves.
- **D5, the motor's nails are left.** They are short on 7 of 21 asking islands, and people carry nails between islands; the libreta keeps the ask.
- **Solo.** Every case is played by one offline player.
