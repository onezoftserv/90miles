# Tasks: los-encargos

## 1. The hand, the waiting page and the call fields (code)

- [x] 1.1 `ConditionData.Kind.ITEM_IN_HAND` appended after `BINOCULARS_SEE` (doc comment), and its case in `ConditionCheck._evaluate` (the selected slot holds `ref_id`, at least `amount`, 1 when 0); verified by `test_los_encargos.gd` (in hand, packed, negate, kinds before keep their numbers)
- [x] 1.2 `FoundPage.while_flag` (doc comment) and `FoundPages.lay` skipping a row whose flag the host's run record lacks, before `due`; verified by `test_los_encargos.gd` (no flag no page; flag set later lays on the next island with the point; a row with no flag unchanged) and the existing found-page tests
- [x] 1.3 `CompanionData.last_island_call` and `last_island_call_flag` (doc comments), `Member.last_called`; verified by the content test reading Yunior's values
- [x] 1.4 Import twice, smoke run and the touched tests pass (`test_los_encargos.gd`, the found-page, condition and companion tests)

## 2. One pay path, a companion's favours, the call (code)

- [x] 2.1 `NpcKeeper.settle_favour(npc_talk, favour, player, at)`: the paid block of `_on_talked` (`_pay`, `set_quest`/`set_favour` to every peer, every role's `favour_done`), and `_on_talked` calling it; verified by Ramón's favour tests (test_first_voices / la-foto / Ramón's tests) passing unchanged
- [x] 2.2 `CompanionKeeper.used`: the payable favour after food and before "flask full" and the need lines (`set_done`, `settle_favour`, `<quest>_done` lines); `prompt_for`: the favour's prompt after cure, dose, flask and food; verified by `test_los_encargos_solo.gd` (prompt "Darle el cargador a Yunior", charger taken, flag set, done lines; food first; done once)
- [x] 2.3 `CompanionKeeper` last-island call: checked in `_arrived` and in `favour_done`, on the last island, alive, ashore, flag set, once a run (`_call`); verified by `test_los_encargos_solo.gd` (lands on the last island with the flag: one call, not again after a reload; handed over there: done lines then the call; not on islands 4 and 5)
- [x] 2.4 Import twice, smoke run and the companion, NPC and found-page tests pass

## 3. Yunior's errands (data and art)

- [x] 3.1 Items `cargador_solar` and `reloj_del_tio` (ODDITY, `spawn_weight` 0, `kept_overboard`, trade values 3 and 4, names and Cuban-speech descriptions in both languages, short names), with hand-drawn 16×16 icons in `tools/art/fixes/items` built by `python -I tools/art/items.py` into `game/assets/art/items` (licence lines, `item_icons.json`); verified by the item and art tests (test_items.py, content tests)
- [x] 3.2 `found_pages.tres`: the charger beside `flotsam_line` from island 3 and the watch beside `balsa_vacia` from island 4, one island each, `scaled_by_finds` false, `while_flag` `companion_yunior_alive`; verified by `test_los_encargos_solo.gd` (none without him; charger on island 3 and watch on the next reef after he joins on island 2; none once he is left behind; laid again on a reload)
- [x] 3.3 `yunior.tres`: the three favours in order (D4 table), `last_island_call` `phone_call` with flag `yunior_el_telefono_done`, the new ending roles (D8) and `Role_chair`'s NOT FLAG condition; verified by `test_los_encargos.gd` (content, favour order and conditions, roles)
- [x] 3.4 `yunior_talk.tres` (generator): the three prompts, the done lines, the chat variants (after the charger, after the truth, after the lie), the uncle line in his base chat, `phone_call`, the five ending lines; every bubble line within 120 characters, soft variants where he swears, no real names; verified by `test_los_encargos.gd` (lines) and `test_yunior.gd` (his line rules)
- [x] 3.5 Import twice, smoke run and the touched tests pass

## 4. Tests

- [x] 4.1 `test_los_encargos.gd`: the condition, the waiting page (with a fixture table), the favours' order and conditions on a bare `NpcTalk` (charger; truth while held; lie while carried; truth after the lie; no lie after the truth), the ending pages (El Niño both and the lie; Devuelto with and without the phone or with him dead; the chair, charged and plain), the lines
- [x] 4.2 `test_los_encargos_solo.gd` (1 player, offline, the real shell): Yunior fed on his cay; the charger laid on the next reef, handed over; the watch laid, the lie (watch kept, no morale lost), then the truth (watch taken, −15 morale); the call on the last island of a short journey, once; the prompts at each step
- [x] 4.3 `test_los_encargos_net.gd` (host and client): the client's prompt offers the charger, the host takes it from its copy and both peers know the favour is done; the client tells him and only the client loses morale; the call is shown on both peers
- [x] 4.4 Import twice, smoke run, the three new test files and every NPC, companion, found-page, ending and condition test pass; `test_run_bot` passes (the bot never meets Yunior, nothing is laid)

## 5. Docs and the change

- [x] 5.1 `docs/CHARACTERS.md` (Yunior's "In the build today": the two errands built), `docs/GAME_DESIGN.md` (Yunior paragraph: the errands, −15 morale for the truth), `TASKS.md` (the `los-encargos` entry ticked with what shipped); verified by reading them back
- [x] 5.2 `OPENSPEC_TELEMETRY=0 openspec validate los-encargos` passes; tasks ticked as they ship

## Workflow follow-up

- Archive `los-encargos` after it merges, with the other changes of this work.
- Tell the endings work which flags Yunior's errands set (`yunior_el_telefono_done`, `yunior_tio_done`, `yunior_tio_callado_done`) and which of his roles fill their slots; tell the islands work the watch's row can move beside El ahogado when the shipwreck reef lands.
