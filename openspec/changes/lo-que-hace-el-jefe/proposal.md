## Why

Playing islands 4 and 5 for the first time, two bosses leave the player without the one thing they need to know.

- **El Viejo**, the old crocodile that nests on the mangrove's skiff, wears the tiger shark's bar: "Ronda el cayo: sigue la balsa que sale". He does neither. The first step to the skiff costs 80 of 100 health while the bar talks about rafts, and nothing says when he has gone hunting and the boat is free.
- **El Tigre** circles a swimmer and takes 60 health while her own bar still talks only about rafts.
- **The hurricane** gives two and a half minutes to tie the raft and find a roof. One bubble says it, for a few seconds. The goal row goes on asking for inner tubes, or to set off into a closed sea, and nothing says which way a roof lies.
- The bar and what the player says are drawn over each other, and a tall card of the libreta covers the bar.

## What Changes

- Each bodied boss has its own bar lines, by what it is doing, in its data. El Viejo's say that he guards the boat, that his jaws are open, that now is the time to hit, that he went hunting, that he sleeps.
- On the storm key the goal row follows the hurricane: tie the raft; find a roof, and which way the nearest one lies; stay put. It never says to set off while the sea is closed.
- Bubbles and marks keep clear of a boss's bar and the hurricane's, and the bar goes under a card that would cover it.

## Impact

- Specs: `creatures-ai`, `ui-shell`.
- Code: `creature_data.gd`, `el_viejo.tres`, `el_tigre.tres`, `boss_bar.gd`, `storm_bar.gd`, `run_hud.gd`, `objective.gd`, `grid_terrain.gd`, `hurricane_tuning.gd`, `hud_text`. No creature, storm or raft rule changes.
