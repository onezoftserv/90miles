# Design: el-inspector

## Shape

```
IslandTravel
└── NpcKeeper "Npcs"
      ├── … (Chivato, Lanchero, Trade, Candados, Comite)
      └── InspectorKeeper "Inspector"   scripts/npc/inspector_keeper.gd   RPC: set_state
```

- `InspectorData` (`scripts/npc/inspector_data.gd`), loaded by `InspectorData.of(id)` from `res://resources/npc_inspector_<id>.tres`: `chance`, `contraband_ids`, `sight_tiles_day`, `sight_tiles_night`, `halt_s`, `run_tiles`, `seize_tiles`, `fine_value`, `bribe_value`, `calm_s`, `signal_every_s`, `signal_noise_tiles`, `watched_npc_id`, `watched_prefix`.
- **Some runs.** `InspectorData.turns_up(run_seed, id)` is one seeded roll. The role answers the NPC keeper's existing `is_gone(id, index)` hook with it, so on a run without him he is never placed and no other code knows he exists.
- **Seeing** is `NpcSight.seen` (the informer's rule; comite-del-cayo). **Carrying** is the host's own copy of the inventory (`InspectorRules.carried`).
- **A stop** is host state per peer (`Book.stops`: seconds left). Each tick: a stopped player who is down, dead or gone is dropped; one farther than `run_tiles` has run; otherwise the clock runs and at 0 he inspects.
- **The inspection** (`_inspect`): every unit of contraband is removed from the inventory; every loose `WorldItem` of contraband within `seize_tiles` of him or the player, with no harvest hold (so not one still in Ramón's trap), is freed on the host (the pick-up spawner removes it on clients). If anything was taken, the fine is `InspectorRules.fine_of`: among the non-contraband stacks priced by `TradeValues` that cover `fine_value`, the one of lowest unit value, `TradeRules.units_for(fine_value, unit)` units of it; when none covers, the stack worth most, whole; categories in `fine_last_categories` (tools, wearables) only when nothing else has value; nothing of value, no fine. Then `calm_s` during which he does not stop that player again.
- **Running** (`_run`): `keeper.informers.hurry_patrol()`, the flag `inspector_called`, and from then a noise at his feet every `signal_every_s` (source `inspector`).
- **The bribe** is the NPC's ordinary hold, as Eusebio's tribute: the first talk is his greeting (which states the rule and the offer), a later talk with an item of value in hand that covers `bribe_value` pays. Bribed: stops cleared, signals stopped, until the clock's day changes.
- **Watched lines.** A second small hook on the roles: `NpcRole.reword(id, lines, player, talk)`, called by `NpcKeeper._on_talked` after the NPC's own talk has decided (and taken and paid). `InspectorKeeper.reword` answers for the NPC his file names while he stands there unbribed: for each state the lines came from, if the dialogue has `watched_<state>`, that state's lines are said instead. `greet` has no watched state, so the first meeting keeps Ramón's own greeting.
- **Sync.** `set_state(npc_id, bribed, called)` to every peer and each joiner words the prompt ("Arreglarse con Garrido" only while unbribed and the hand can pay). His calls go through the keeper's `call_out`.
- Run flags: `inspector_fined`, `inspector_called`, `inspector_bribed`.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: shopkeepers who turn on a thief, and guards woken by an alarm. Borrowed as an idea: a person who is harmless until you carry the wrong thing past him. Rejected: a fight.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row "El inspector"):
  - *Bunnyman*: a villager who is peaceful unless the player carries a certain kind of food, and then goes for them. Borrowed: what is in your pockets decides how a neutral person treats you, and emptying them is the way past. Rejected: an attack; ours takes the goods and a fine, and the danger comes only if you run.
  - *Pig King* and trade's "tradable" worth: borrowed for pricing the fine and the bribe in items.
  - *Antlion* (through el-chivato): the consequence is somebody else arriving.

## Decisions (made without the owner, for review)

1. Chance 0.5; sight 6 / 3 tiles; stop 6 s; run at 9 tiles; seize within 3 tiles; fine worth 3; bribe worth 4; calm 20 s; signals every 20 s of 12 tiles.
2. The bribe costs more than one fine but saves the lobster and the day.
3. The fine is taken from one stack, never spread over several, and the cheapest way: a first version took the most valuable thing, which took a player's knife for one lobster. Tools and worn things pay last.
4. A player who goes down while stopped is left alone.
5. The reward's lobster is not exempt.
6. No sound cue of his own.

## Risks

- The run bot fishes Ramón's traps and does his favour. He turns up on seed 1 and the bot still wins there (tasks 3.1). If the bot's seed starts losing after a patrol change, teach it to eat the lobster at once on island 3.
- recetas-de-oficio and trade also own states in `ramon_talk.tres`; the watched states are appended and none of theirs is touched.
