# Proposal: el-manual

## Why

`recetas-de-oficio` gave each player recipes of their own and a way for the run to teach one (`EffectData` TEACH_RECIPE: Ramón's favour, a found page). The DST study's engagement review keeps two ideas that build on it and that nothing does yet: *El manual* ("solving a puzzle teaches a rare recipe") and *Te tiro un cabo* ("an NPC lends one or two charges of a recipe you can't make yet"), and merges them. Today every taught recipe is some background's own, so a party that holds that background learns nothing; and a favour is all or nothing. A recipe no background starts with gives every party something to find, and a loan gives a trader something to sell that is not goods.

## What Changes

- **A recipe only the run gives.** `RecipeData.taught_only`: no background knows it from the start. The first one is the *Amarre marinero* (`raft_amarre.tres`): a mend worked at the raft with 1 rope alone, 10 s, +45 integrity (the ordinary mend takes 1 driftwood and 1 rope for +35). It is a raft job, so it can be used on every island that has the raft, reefs included, which have no workbench.
- **The soaked manual.** On one island of the run, picked from the run seed among islands 2 to 5, three loose pages lie on dry land far from the landing and from each other, and the manual's covers wait on a stand near the landing. A page is picked up with a 1 s hold and counts for the whole party. While pages are missing the stand only counts them ("[E] Mirar el manual (1/3)"); with all three, a 3 s hold puts it together ("[E] Armar el manual (3/3)") and teaches the recipe to the solver's party for the run, through the existing taught-recipe path, so each player sees "Aprendiste: Amarre marinero".
- **Te tiro un cabo.** A TEACH_RECIPE effect with param `lend` lends the recipe for `count` makes instead of teaching it: the player can make it, the raft's list shows it with the makes left ("Amarre marinero (2)"), each make spends one (a raft job when it opens, a bench craft when it is made), and after the last the recipe is gone again. Tito, the trader on the last reef, sells one such loan of the lashing (2 makes, 4 chavitos, once a run) as an ordinary favour row of his data: two strong mends before the last crossing.

## Solo

One offline player finds all three pages, puts the manual together and learns the recipe alone; the "party" is that one player. A loan is one player's by nature. Nothing needs a teammate. `test_el_manual.gd` runs with exactly 1 player, offline; `test_el_manual_net.gd` covers a host, a client and a joiner.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Islands that may hold it | 2 to 5, one a run | `manual_tuning.tres` |
| Pages | 3 (an island with room for fewer than 2 holds none) | `pages`, `pages_min` |
| Stand | 4 to 14 steps from the landing | `stand_min_walk`, `stand_max_walk` |
| Pages | 10 steps or more from the landing, 8 tiles apart | `page_min_walk`, `page_apart_tiles` |
| Holds | page 1 s, stand 3 s | `page_hold_s`, `stand_hold_s` |
| Lashing | 1 rope, 10 s, +45 integrity | `recipes/raft_amarre.tres` |
| Tito's loan | 2 makes, value 4, stock 1 | `npc_trader_tito.tres` |

## Not in this change

A mechanism puzzle (valves in a hinted order), more taught-only recipes, a loan as a quest reward, and the trade panel naming which recipe the row lends.
