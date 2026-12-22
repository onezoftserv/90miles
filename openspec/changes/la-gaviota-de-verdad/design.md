# Design

The other way to make the words true was to change the gull: only the selected slot, or only when nobody faces it. That is a difficulty change, and the creature's requirement (first FOOD slot, `Inventory.held_food`) is written on purpose. So the words change.

The tip is data (`theft_tip_es`, `theft_tip_en`), so another thief gets its own with no script. It comes once a run for each kind of thief. The HUD of the robbed player remembers it, and a player who rejoins may read it again, which does no harm.

Rejected: a tutorial card on the first palm. The card would come before anybody knows why it matters. The first lost coconut is when they want to know.

## Reference games
- Shattered Pixel Dungeon, `Thief.steal`: the log names what was taken, and the mob's description says how it runs. Borrowed: the description has to be right, since it is the only manual there is.
- Brogue CE, monkeys (`MA_HIT_STEAL_FLEE`, `specialHit` in `Combat.c`): the message names what was taken and the sidebar text says it will run. Same split.
- DCSS, `hints.cc`: a hint appears once, the first time the thing happens. Borrowed: once, at the moment.
- Don't Starve Together (wiki: Splumonkey, Gobbler): thieves take what lies loose and chests keep it safe. Same rule, ours is the tied bundle.
