## 1. Data and check

- [x] 1.1 `poi_data.gd`: `sign_talk_npcs` (Sign group), in the reference fields
- [x] 1.2 `call_sign_el_pilote` in `tomas_talk.tres` and `ramon_talk.tres`; `el_pilote.tres` names both
- [x] 1.3 `content_validator.gd`: `check_sign_talk`

## 2. The exchange

- [x] 2.1 `island_sign.gd`: signal `was_read(reader)` on the host after a read lands
- [x] 2.2 `sign_talk_keeper.gd`: readers, speaker, earshot, once a run, the RPC, each peer's paced queue
- [x] 2.3 `npc_keeper.gd`: makes the role

## 3. Tests

- [x] 3.1 `test_pies_secos.gd`: data, the check's reports, the lines fit a call window, the queue's pacing and holds
- [x] 3.2 `test_pies_secos_solo.gd` (1 player, offline): through the shell on the final bar with Ramón, with Tomás, out of earshot, unread, once a run
- [x] 3.3 `test_pies_secos_net.gd` (host and client, ENet): the client reads, both peers show the lines, a held client waits
- [x] 3.4 Import, smoke, the touched and neighbouring tests; the full GUT suite in its CI shards

## 4. Docs

- [x] 4.1 `ISLANDS.md`, `CHARACTERS.md`, `TASKS.md`
