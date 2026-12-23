# Design: el-sueno-no-corre-la-musica

- **D1 One helper, asked by whoever times a sound.** The alternatives were a wall clock in each script, which a test cannot step, and slowing the rest, which is the players' time. Dividing the frame by the world's rate keeps every `step(seconds)` as it was for the tests.
- **D2 A line's letters and its notes stay together.** The notes of a talking person follow the letters as they show, and those run with the world.
- **D3 A test reads the audio scripts** and fails when a new one counts by the world's `delta` alone, because this fault cannot be heard in a check with nobody asleep.

## Reference games

- **Don't Starve Together** (wiki "Sleeping", "Tent"): sleep there runs at the world's own pace, with the night's music as it is. Nothing to borrow for a faster world.
- **Shattered Pixel Dungeon** (`resting` in `Hero.java`), **Brogue CE** (`autoRest()` in `Time.c`) and **DCSS** (`_do_rest()` in `main.cc`): turns pass at once and the music, where there is one (Shattered), is on a clock of its own. Borrowed: that the music never hears about the turns.

## Solo

A lone player who sleeps is the whole party, so this is heard most in solo. Checked with one offline player.
