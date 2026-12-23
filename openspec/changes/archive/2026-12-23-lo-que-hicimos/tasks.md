## 1. Words

- [x] 1.1 150 lines: fifteen deeds, ten companions, in Spanish and English.
- [x] 1.2 Read by a second reader (Cuban voice, English, true in every ending of each deed): 45 of the 150 reworded.

## 2. Who says them

- [x] 2.1 `NewsKeeper.aired`: the topics called out on this island, kept with a saved run and cleared on landing.
- [x] 2.2 `NpcTalk.fresh_news` leaves them out.

## 3. Checks

- [x] 3.1 `test_lo_que_hicimos.gd`, with exactly 1 player, offline: a line for each deed, in both languages, that fits over the head; every deed is a flag the game sets; killed or driven off both count; nobody thanks for a favor of their own; one voice a topic on each island, the others on the next one or when asked.
- [x] 3.2 The tests of the news, the companions' talk and the language; the full suite in CI.
