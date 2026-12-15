## 1. Data and memory

- [x] 1.1 `ChainData.short_name_es` / `short_name_en` / `short_name(locale)`; the six fork and final chains carry theirs (D4); verify: `test_la_ruta_marcada.gd` reads them, the content check passes
- [x] 1.2 `Libreta.seen_to` and `see_ahead(index)` (only raises); the libreta keeper follows the island's lookouts and raises it for its own player on the island: every stop left for the lighthouse's vantage, the next for a lesser one (D2); verify: unit cases on the keeper with a stub lookout, a player off the island learns nothing

## 2. The page

- [x] 2.1 `LibretaPage.fork_marks()` and the names' labels under each known fork (D1, D5, D6); `show_state(..., path, heading)`; `follow` reads `history` and `next_heading()` from the keeper by name and redraws when they change (D3); verify: unit cases for the next fork with its heading, a passed fork with the island taken, a stop beyond shown only after `see_ahead`, a turned heading, a line journey with no names, both languages
- [x] 2.2 Widths: every fork of the shipped journey, run seeds 1 to 40, both languages, stays inside the track (D5); verify: the case passes

## 3. Through the shell and the network

- [x] 3.1 `test_la_ruta_marcada_solo.gd` (1 player, offline, fixture journey with forks after the lighthouse: land, read the next fork, climb, read every fork left, cross, read the passed fork with the lighthouse in ink); verify: passes
- [x] 3.2 `test_la_ruta_marcada_net.gd` (host and client on the lighthouse: the host's climb marks the client's libreta; a client whose player has left the island learns nothing); verify: passes
- [x] 3.3 Docs: `docs/ISLANDS.md` (the lighthouse's "Built as"), `TASKS.md` (the follow-up struck, an entry); verify: they name what shipped
- [x] 3.4 Import twice, smoke run, the libreta, rumbos, lighthouse and journey tests, `openspec validate la-ruta-marcada`; verify: clean
