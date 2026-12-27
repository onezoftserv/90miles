## Context

`dicho-como-es` gave whoever is under cover their own first line of the hurricane, and asked the island whether the cell shelters now. On the sand it does until the sea gets there. The other two are older texts that no change had read in that place.

## Reference games

- **Brogue CE**: borrowed. `updateFlavorText` (`Time.c`) picks what the player is told of where they stand from the tile and from what they wear, each time it is asked, so the sentence is about this cell and this moment.
- **Shattered Pixel Dungeon**: borrowed. `actors/buffs/Hunger.java` words hunger by its own step (hungry, starving) and by nothing else: a sentence tied to a meter speaks of the meter.
- **DCSS**: borrowed for the ending. `hiscores.cc` (`death_description`) builds the end of a game from what that game was, one phrase at a time, and not from one text for all.
- **Don't Starve Together** (wiki: Hunger, Character quotes): borrowed. A character's hunger lines name hunger, and there are others for the heat and for the dark.

## Decisions

1. **The storm's line asks what the goal asks**: `TideKeeper.surge_takes(cell)`, which is true from the moment the sea starts to rise for every ring it will climb. A roofed cell is left out, because the island keeps it as shelter with water on it (`GridTerrain.is_roofed`). A house's back room is not roofed, and the surge takes it: whoever stands there is told to get inside too.
2. **The text changes, not the moment it is said.** A "by day only" on one line of ten would make the pool smaller at night to keep a word. The neighbour can be funny without the sun.
3. **"Pisas" only in *Solo*.** A lone player who lands with a companion reads *Todos* or *Los que llegamos*, where "we" is right.
4. **A norte does not stop a hot day.** The two are separate in the rules (the clouds change no meter), and a hot day that is not said would double the thirst in silence. So it is told, with the clouds in it.
5. **Another word for the stranger's fire, and no second sign.** The smoke's sign is for people to go to, and this fire is one to keep away from.
6. **The tests read the pools, not the three lines**: no line of thirst, hunger, energy or Ánimo names the sun, and no line of the narrator in *Solo* says "we", in either language.
