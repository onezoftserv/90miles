# Tasks: la-foto

## 1. Data model

- [x] 1.1 `NpcSpawnRuleData.last_island` and `NpcPlacement.rule_for` reading `Journey.is_last(index)`
- [x] 1.2 `FoundPage.from_island` and `scaled_by_finds`; `FoundPages.lay` skips earlier islands, uses rate 1 for a one-off, lays an item once per call
- [x] 1.3 `EffectApplier`: `UNLOCK_KEEPSAKE` sets the run flag `keepsake_<id>`; `Recuerdos.open_from_flags` and `RecuerdosKeeper.close_run` open them

## 2. Favours and joining

- [x] 2.1 `NpcTalk`: favours by list (done set, `payable`, `quest_done` property, first-meeting ask for a later favour, prompt and done flag of a favour)
- [x] 2.2 `NpcKeeper`: pay the favour held, `set_favour` RPC and the joiner path, prompt words the payable favour, `JOIN_PARTY` joins after the talk
- [x] 2.3 `CompanionLot.joins_by_favour`; `lot_rule`, `CompanionKeeper.talk` and the keeper's budget leave such an NPC out; `CompanionKeeper.join_later`; companion talk passes the talking player to its states
- [x] 2.4 `TradeKeeper.talk_finished` opens no panel once the trader's figure is gone

## 3. Content

- [x] 3.1 `items/foto_del_hijo.tres` with a hand-drawn icon (art recipe entry, built icon)
- [x] 3.2 `pois/balsa_del_hijo.tres`; two photo rows in `found_pages.tres`
- [x] 3.3 `npcs/ramon.tres`: last-island rule, `max_per_run` 3, `ramon_la_foto`, companion block, ending flags and roles
- [x] 3.4 `dialogue/ramon_talk.tres`: photo greeting and ask, hand-over, prompt, companion chat and flask lines, ending lines
- [x] 3.5 `ending_el_nino.tres` `beach` slot, `ending_devuelto.tres` `deck` slot; `nudo_pescador.tres` hint

## 4. Tests and docs

- [x] 4.1 `test_la_foto.gd` (pure)
- [x] 4.2 `test_la_foto_solo.gd` (one offline player through the shell)
- [x] 4.3 `test_la_foto_net.gd` (host and client)
- [x] 4.4 Re-pin what moves (art recipe count, any island-4 pick-up counts) with a dated note; run the related suites
- [x] 4.5 `docs/CHARACTERS.md` (Ramón's build note), `TASKS.md`
