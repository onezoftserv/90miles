## Why

`docs/reviews/2026-12-22-companions-quests-endings-review.md` found that a companion costs a lone player more than they give: a careful player won 12 runs in 20 with nobody, 7 with Papo and 5 with three. And several of them give nothing a player can point at: Ramón, Marisol and Yunior have no skill at all, and Papo's saves a few seconds a mend. *Todos* asks a player to bring people, so bringing them has to be worth it.

## What Changes

- **Each companion gives something you can feel.** Papo plugs leaks at sea by himself and beaches the raft with less harm. Dayana and Doctor Alfredo give health back while you are up beside them, not only asleep. On each island, and again every few minutes of a long stay, Yusnavy tosses you a coconut, Marisol two (one from her, one from the stowaway), Ramón a salted fish or a coconut, and Yunior a stick, a coconut, nails, a rag or a rope. El Chino, Tania and Tomás keep what they do.
- **Look after them and they give.** The one who brings things does it while their badge asks for nothing, or only for a refill: not thirsty, hungry, hurt or frightened.
- **The run bot can take companions along**, and looks after them with the real hand-over, so this can be measured again.
- What they say does not change, and neither does what they need.

**Solo:** all of it works, and is tested, with one player offline.

## Impact

- Specs: `npcs-dialogue`, `crossing`.
- Code: `companion_data.gd`, `companion_skill.gd`, `companion_keeper.gd`, `crossing.gd` (leaks), `island_travel.gd` (landing wear), seven companions' data, the run bot and its table.
- Docs: `GAME_DESIGN.md` §11.
- Not touched: dialogue, HUD, menus, art, sound, saved runs.
