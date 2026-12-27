# Design: al-despertar

## Decisions

- **D1. The bill stands beside the bars**, where the words of `por-que-se-mueve` stand. The line at the top already says how one woke up; four numbers more would not fit in it, and beside its bar a number needs no name.
- **D2. In the points one sees.** The difference between the two numbers the row showed, so nobody finds 30 where they count 31.
- **D3. Only what moved, and only one reason.** The rest is the reason for all of them. Ánimo is the exception: it fell because there was no light, and that can be mended tomorrow.
- **D4. Any way of getting up.** Woken by a raid is when one most wants to know.
- **D5. A third of a second late.** A client's last meters of the rest are still on their way when it hears that it is up.
- **D6. Salud only for the hurt.** A whole sleeper has one bar to look at. Once there it stays to the end, so one sees it fill.
- **D7. The offer promises what the rest gives**, not what the body mends by itself beside it, nor what a healer in the company adds: it may turn out better, never worse. It counts as far as the stomach pays and as long as the Sed lasts, takes off what a wound still takes, and counts as dark the hours after the fire has gone out.
- **D8. The arrows over closed eyes are measured**, as the ones on the HUD are, and not worked out from what a rest should give. Somebody asleep under a cloud of mosquitoes saw an arrow up beside a number that went down. A line says what is on them.
- **Solo.** One offline player under the hut with no fire is the case that lost 25 Ánimo without a word. All of it is tested with one; a client reads its own.

## Reference games

- **Don't Starve Together** (wiki: *Tent*, *Siesta Lean-to*, *Sleeping*): sleep gives health and sanity and takes hunger by the tick, with the badges in sight. Borrowed: nothing about a rest is hidden. Ours covers the picture, so it is told at the end.
- **Shattered Pixel Dungeon** (`Hero.rest`) and **Brogue CE** (`autoRest` in `Time.c`): the bars are on show while one rests. The same.
- **DCSS** (`_do_rest()` in `main.cc`: a rest goes on until health is back): borrowed, that health is a reason to stay down, so the screen says that it still rises ("La Salud sigue subiendo").

From our earlier changes' notes and from memory; their sources were not read again for this one.
