## Context

Found by reading #737 and #741 against the game, by three readers and one who tried to refute each find.

## Decisions

- **D1. Asked at the end, not on the way.** A hold goes on while the key is held and its target stands, as before, so a job that is theirs again before the time is up is still done. Whether it is theirs is asked once, as the time is up. The press is then spent: nothing is done, nothing is paid, and the next one is a new press.
- **D2. In the one place all holds pass through.** The jobs aboard ask for themselves (`Crossing`), and most of those ashore did too. `InteractionHold` is where they all end, so nothing new has to remember it.
- **D3. A row that warns.** What is about to fall is told by a sound with a time of its own (`SoundData.caption_s`), so the data already says which rows these are. They go after what was heard once and before a warning that goes on. The first way thought of, "the one heard longest ago goes", would have thrown out "Teléfono callao", which stays 5 s so that it can be read. A place's loop that finds both rows taken (a motor's and a bolt's, with large letters) asks again until it has one: it is written once, as it starts to be heard, and would otherwise not be written at all.
- **D4. The needlefish hunts only as it leaps.** Swimming beside the raft it does nothing. Its 0.6 s of tell is when the bubble must not hide it.
- **Solo.** `test_lo_que_ya_no_es_suyo_solo.gd` runs with exactly 1 player, offline, and has all four. A launch held by one while another brings the last piece needs two; alone the case is the *fogatica*.

## Reference games

- **Don't Starve Together**: an action is checked again as it is carried out, and one that no longer fits fails with nothing spent. Borrowed.
- **Shattered Pixel Dungeon**, **Brogue CE** and **DCSS**: an action takes its turn whole, so nothing can change halfway; nothing to take.

From memory: no source or wiki page was read again for this one.

## Risks

- Somebody holds the key to the end and nothing happens. The ring and the prompt went before that, which is what tells them.
