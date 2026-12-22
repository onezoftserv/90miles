## Context

`WayOut` and `Encargos` already write have/need lines on the libreta page. The recipes a player knows come from their crafter, and `CraftList.offers` and `SitePlacer.grounds` say where each is made.

## Reference games

- **Don't Starve Together** (wiki: Crafting/DST; `docs/REFERENCE_DST.md` "Crafting menu"): the crafting menu opens anywhere and shows what each thing asks for and what is missing. Borrowed: reading a recipe away from its station. Rejected: making it from the menu, filters and pins; our recipes are few and the page scrolls.
- **Shattered Pixel Dungeon** (`WndJournal.java`, `AlchemyTab`): recipes are read in the journal, away from the alchemy pot. Borrowed: they live in the player's book. Rejected: finding recipe pages first; here a player knows their recipes from the start.
- **Brogue CE** and **DCSS** have no crafting.

## Decisions

- **In the libreta, not a new window.** It already answers "how do I leave" and "what was I asked", with the same kind of line.
- **Only what the bag touches, plus the basics.** All recipes at once would be over twenty rows before the diary. A basic is a recipe with a low list order, the value the bench list already sorts by; the small fire gets one.
- **A missing thing in the bag never hides a recipe**, unlike the ground prompt, which needs everything first.
- **The hand is named.** Four ground recipes work only with a certain thing in hand, and nothing said it.
