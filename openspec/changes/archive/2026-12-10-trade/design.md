# Design: trade

## Shape

```
IslandTravel
└── NpcKeeper "Npcs"                 scripts/npc/npc_keeper.gd   (first-voices; now hosts roles)
      ├── TradeKeeper "Trade"        scripts/npc/trade_keeper.gd RPCs: ask, set_state, answer
      ├── InformerKeeper "Chivato"   (el-chivato)
      ├── BoatmanKeeper "Lanchero"   (el-lanchero)
      └── DominoKeeper "Candados"    (candado-de-domino)
HUD
└── TradePanel (HudHoldPanel)        scenes/npc/trade_panel.gd, hold_panel.gd
```

- **Roles.** `NpcRole` (`scripts/npc/npc_role.gd`) is a child of the NPC keeper at a fixed name, so its RPC path is the same on every peer and `game_shell.gd` needs no edit. The keeper calls each role's hooks: `island_ready`, `npc_placed`, `talk`, `prompt`, `favour_done`, `talk_finished`, `open(hud)`, `tell_joiner(peer)`, `is_gone`. A role is not an autoload.
- **Role data by path.** `TraderData.of(id)` loads `res://resources/npc_trader_<id>.tres` lazily. Flat files in `resources/`, because a new subfolder there must be a registered content type (the smoke run says so) and these are tuning for one script, not content with ids.
- **Value.** `TradeValues.value_of(item)`: the item's own `trade_value` if above 0, 0 if below, else its category's value from `npc_trade_values.tres`. Not pick-up-able or still concealed: 0.
- **Sums** are pure (`TradeRules`): `price = ceil(value x (1 + markup x wariness))`, `units = ceil(price / unit value)`, `calmed = wariness - calm_per_value x gift value`. The panel and the host use the same functions, so the price shown is the price taken.
- **Host authority.** `ask(npc_id, offer_index, item_id)` is `any_peer`. The host checks the asker (alive, standing, has met the trader, within `reach_tiles`, not faster than `ask_gap_s`), reads the held item from its own copy of the inventory and ignores the client's count. Goods that do not fit lie at the trader's feet. `set_state` (wariness, sold per offer) goes to every peer and to each joiner; `answer` goes to the asker alone.
- **Favour offers** have no item: `effects` (meter changes) are applied to the asker through `EffectApplier`.
- **The answer is the trader's line.** `TradeRules.ANSWER_STATES` maps each answer to a dialogue state (`trade_ok`, `trade_gift`, `trade_short`, `trade_no_value`, `trade_sold_out`) in his own `DialogueData`.
- **Panel.** `HudHoldPanel` is a small list window in the HUD kit's `HudPanel` style, bottom left above the inventory band: up/down to pick, interact to choose, pause to leave. `NpcTalkPanel` gained a `finished` signal; the keeper opens the trade panel on it, so the two never overlap.
- **Placement.** `NpcPlacement.cell_for` takes the cells already used, so two people who share a POI rule never stand on each other.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source file or function could be read or cited; this is left as task 4.2. Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: all three sell from fixed shops for gold. Rejected: a currency. A balsero has things, not money, and the joke of the chavito is that it is worth more to a man on a cay than it was at home.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md`):
  - *Pig King* ("A barter NPC"): things handed over one at a time, each kind with its own worth, resolved on the host, playable alone. Borrowed: per-item worth as data, the hand-over of one held thing. Rejected: paying out a currency.
  - *Crabby Hermit* ("Favours and friendship"): favours warm her and her shop improves. Borrowed: doing the NPC's favour takes his wariness away and so lowers his prices. Rejected: a friendship ladder with levels.
  - Our study's row for trade (the "tradable" idea: any item may carry a worth): borrowed as the `trade_value` field.

## Decisions (made without the owner, for review)

1. Category values: water 2, food 2, plant 1, tool 4, material 1, wearable 3, oddity 2. Chavitos 5, ration book 3, spark plug and fuel hose 2.
2. Wariness at the start: Ramón 0.5, Mirta 0.6, Tito 0.8; markup 0.5 (a fully wary trader charges half again); a gift calms 0.1 per point of worth.
3. Wariness is the party's, not each player's.
4. No sound cue: the panel is silent.
5. The gift row gives exactly one unit, so nobody gives a stack away by mistake.

## Risks

- recetas-de-oficio also edits Ramón's files; the edits here to `ramon_talk.tres` are appended states only.
- A later item with a negative `trade_value` is worth nothing by rule, which is how to mark "nobody wants this".
