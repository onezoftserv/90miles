## 1. Words

- [x] 1.1 110 lines in Spanish and English: a second and a third telling of the six endings.
- [x] 1.2 Read by a second reader (true with one survivor or four, with or without a loss; fun and never cruel; no joke twice): 19 reworded.
- [x] 1.3 88 lines more: a second way for what each NPC's ending role says.
- [x] 1.4 Read by a second reader: 36 of the 88 changed, and four old lines that named a raft, a pier or a "jon" where the ending may have none.

## 2. Which telling

- [x] 2.1 `EndingScene.retelling`: the other words of a scene, by the line they stand for.
- [x] 2.2 `Perfil.times_read`, counted as the ending is kept; `Finales.next_telling`.
- [x] 2.3 The host's next tellings in the run's state, one telling for the whole party.
- [x] 2.4 `EndingScene.slot_lines`: the way of an NPC's page by the telling.

## 3. Checks

- [x] 3.1 `test_cada_llegada_su_cuento_solo.gd`, with exactly 1 player, offline: three tellings of every ending, page for page and in both languages; four landings; an old profile; one read with friends; two ways for every NPC's page, and Papo's in turn; the third landing through the real shell. `test_el_mismo_final_net.gd`: a host, a client and a late joiner read the host's second telling.
- [x] 3.2 The tests of the endings and the profile; the full suite in CI.
