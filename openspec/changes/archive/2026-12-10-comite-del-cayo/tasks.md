# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `ComiteData`, `npc_comite_fefa.tres` (an embedded `InformerData` for the night watch), `npc_trader_fefa.tres`.
- [x] 1.2 NPC `fefa.tres` (island 6, palm grove), her look and `fefa_talk.tres`, handwritten es + en: Cuban by day, formal as the watch. Verified by `test_comite_del_cayo.gd` (the post is data with handwritten lines).

## 2. Rules and host

- [x] 2.1 `NpcSight.seen`: the informer's sight rule as one static function.
- [x] 2.2 `ComiteKeeper` (role "Comite"): the night watch on `InformerWatch`, the forget rule, the patrol through `InformerKeeper.hurry_patrol`, the signal noise, `set_alarm` to every peer and joiner. Verified by `test_comite_del_cayo.gd` (solo: at night the light sees and the dark does not; a talk at night is being seen; the post brings the patrol by the informer's call).
- [x] 2.3 `NpcRole.closes_trade`, `NpcKeeper.trade_closed`, asked by `TradeKeeper` before the panel and before an ask. Verified by `test_comite_del_cayo.gd` (solo by day the post talks and trades; closed at night) and `test_trade.gd` unchanged.
- [x] 2.4 `ComitePost`: the porch and the pool of light, drawn on every peer.
- [x] 2.5 Host and client: `test_people_wave3_net.gd` (the client in the light is seen on the host; the client's ask at night is refused).

## 3. Balance

- [x] 3.1 `test_run_bot.gd`: 5/5 on 2026-12-10 with the post on island 6; seed 1 attentive solo wins.

## 4. Left open

- [ ] 4.1 Read the three roguelikes in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.2 A sound for the call and a lamp sprite from the kit (drawn shapes now).
- [ ] 4.3 The night's darkness shader does not treat the porch lamp as a light source; the pool is a tint under it.
- [ ] 4.4 An ending or later line that reads the `comite_informed` flag.
