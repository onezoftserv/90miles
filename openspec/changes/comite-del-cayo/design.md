# Design: comite-del-cayo

## Shape

```
IslandTravel
└── NpcKeeper "Npcs"
      ├── … (Chivato, Lanchero, Trade, Candados)
      └── ComiteKeeper "Comite"      scripts/npc/comite_keeper.gd   RPC: set_alarm
NpcFefa (NpcBody, every peer)
└── ComitePost                       scripts/npc/comite_post.gd     drawing only
```

- `ComiteData` (`scripts/npc/comite_data.gd`), loaded by `ComiteData.of(id)` from `res://resources/npc_comite_<id>.tres`: an embedded `InformerData` (`watch`: `notice_tiles_night` is the light's reach, `notice_tiles_day` 0, then `grace_s`, `tell_at`, `signal_every_s`, `signal_noise_tiles`), `forget_s`, `lamp_offset_tiles`, the light's two colours.
- **The watch is the informer's.** `ComiteKeeper` owns one `InformerWatch` per post and steps it exactly as `InformerKeeper` steps Eusebio's: `watch.step(delta, day, in_light, data.watch)`. "In the light" is `NpcSight.seen(session, lamp, tiles)`, the informer's sight rule lifted into one static function (alive, on the island, not dropped, `stealth_state == VISIBLE`, within reach). Informing calls `keeper.informers.hurry_patrol()`, the same public function Eusebio uses, and the signal is `session.events.make_noise(...)` with source `comite`.
- **Forgetting** is the one rule added on top: while the watch is SEEN the keeper counts the seconds nobody stands in the light; at `forget_s` the watch goes back to IDLE and she calls `call_forget`.
- **Day and night** are read from the clock every peer already has (`data.lit(phase)`: the informer data's night reach is above 0 from dusk to dawn). When the lamp is off the keeper resets the watch.
- **Trade.** Nothing new: she has a `TraderData` file, so `TradeKeeper` serves her. Two small hooks were added to the roles: `NpcRole.closes_trade(id)` (default false) and `NpcKeeper.trade_closed(id)`, which `TradeKeeper` asks before opening the panel and before deciding an ask. `ComiteKeeper.closes_trade` answers `lit(id)`.
- **Talk.** By day the role returns `{}` and the NPC's own talk runs (`greet`, then `chat`). At night it answers with the `night` state and notices the talker.
- **Sync.** The host sends `set_alarm(npc_id, on)` to every peer and to each joiner when the watch leaves or returns to IDLE. A client uses it only to colour the light; whether the lamp is lit comes from the clock.
- **Drawing.** `ComitePost` is a child of the keeper's body on every peer (added when `NpcKeeper.placed` fires): two posts, a plank roof, a board, a lamp, and at night two filled circles and a rim. Simple shapes in the master palette; no new art.
- The run flag `comite_informed` is set when the post informs.

## Reference games

`reference/` is not cloned in this checkout, so no roguelike source could be read or cited (task 4.1). Nothing is copied from any game.

- **Shattered Pixel Dungeon / Brogue CE / DCSS.** From memory only, unverified: shopkeepers who are safe until provoked, and light as something monsters see you by. Borrowed as an idea: a lit area as the thing that sees. Rejected: a hostile shopkeeper who fights.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md` and our study's row "El Comité del cayo"):
  - *Pig Village* / *Pig*: villagers who trade and help by day and are something else to be near after dark. Borrowed: one place with two faces split by the day phase. Rejected: villagers who turn into monsters, and anything of their numbers.
  - *Pig King*: borrowed already by trade (hand-over of a held thing).
  - *Antlion* (through el-chivato): warnings before the consequence, and the consequence is somebody else arriving.

## Decisions (made without the owner, for review)

1. Light reach 4 tiles, grace 20 s with warnings at 60 % and 30 % left, forget after 8 s out of the light, signals every 20 s of 12 tiles (the patrol's minimum is 8).
2. Dusk counts as night (the informer data's own split): the lamp is lit a phase before the dark.
3. Offers: 2 salt for 3, a tin for 4, a glass of lemonade (thirst +40) for 2; wariness starts at 0.4.
4. An alarm does not raise her prices the next day. It could; trade's wariness is the party's and belongs to trade.
5. No sound cue of her own; the patrol's cues play when a boat answers.

## Risks

- The run bot neither hides nor reads the sky. It still wins seed 1 (see tasks 3.1); if a later patrol change makes the squad deadlier, teach the bot to keep out of the light.
- `InformerWatch.step` resets on a new clock day; the keeper also resets at dawn itself, so a change to when the clock's day turns does not carry an alarm into the morning.
