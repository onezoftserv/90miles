# Tasks

Built on 2026-12-10 without waiting for owner answers. The calls are in proposal.md "Calls made without the owner" and design.md "Decisions".

## 1. Data

- [x] 1.1 `ItemData.trade_value`; `TradeValues` and `npc_trade_values.tres`. Verified by `test_trade.gd` (food and junk both have a value; hidden and fixed things have none).
- [x] 1.2 Items `cuc_coin`, `ration_book` with hand-drawn icons in the master palette. Verified by `test_content_validator.gd`, `test_art_tracked.gd`, `test_art_palette.gd`.
- [x] 1.3 `TraderData`, `TradeOfferData`; `npc_trader_ramon.tres`, `npc_trader_mirta.tres`, `npc_trader_tito.tres`.
- [x] 1.4 NPCs `mirta.tres` (island 4), `tito.tres` (island 6), their looks and handwritten talks, es + en; Ramón's five trade answers. Verified by `test_trade.gd` (the three traders are data with their lines in both languages).
- [x] 1.5 `hud_text.tres`: the panel's lines.

## 2. Rules and host

- [x] 2.1 `TradeRules` (price, units, calming, stock). Verified by `test_trade.gd`.
- [x] 2.2 `NpcRole`, the keeper's role hooks, `NpcPlacement` occupied cells. Verified by `test_first_voices.gd`, `test_first_voices_solo.gd` (re-pinned 2026-12-10: the second reef now holds a trader who is not Ramón).
- [x] 2.3 `TradeKeeper`: ask, answer, wariness, stock, favour offers, joiner state. Verified by `test_trade.gd` (solo) and `test_people_net.gd` (a client's trade is decided on the host).

## 3. Panel

- [x] 3.1 `HudHoldPanel`, `TradePanel`; opens when the talk ends. Verified by `test_trade.gd`.

## 4. Left open

- [ ] 4.1 A sound for a trade done (silent now).
- [ ] 4.2 Read the three roguelikes' shop code in `reference/` (not cloned here) and add file and function names to design.md.
- [ ] 4.3 `test_people_net.gd`'s two joiner tests fail on 2026-12-10 with the engine's `!_has_authority(spawner)` error, which also fails `test_sandbar_net.gd` and `test_first_voices_net.gd` in the shared checkout (another change in flight). Re-run when that settles.
