# Design: en-cualquier-bocina

*En cualquier bocina*: on any speaker.

## Decisions (each with its reason)

- **D1 Add, do not lift.** A louder 60 Hz heartbeat is still nothing on a laptop, and shakes the table on a good set. Each sound gets a part between 300 Hz and 2 kHz, what a real one has too: the chest that answers a heartbeat, a motor's buzz and its breath, the breath across the jug's mouth. The ear then puts the low note there by itself, because the upper partials belong to it.
- **D2 The rule is the tier's, not the sound's.** What is left over 250 Hz may be at most 9 dB under the level the tier asks for. An alarm on a small speaker is then still above the beds (11 dB under an alarm, and themselves thinner there). Thunder stays at 8.5 dB: it is the lowest thing in the world and has its rain and its flash.
- **D3 A filter in a dozen lines, no library.** The check runs in CI with Python alone, like the rest of `mix.py`: a second-order high-pass at 250 Hz, 12 dB an octave, which is roughly how a small speaker falls away. It adds six seconds.
- **D4 The music is not asked.** It is a whole band with its own upper parts (nothing in it lost more than 6 dB), and its Ogg files cannot be read by the standard library.
- **D5 No "small speaker" option in the settings.** One more switch that nobody finds. One set of sounds that works everywhere is better.

## Reference games

- **Shattered Pixel Dungeon** is played mostly on phones. Its warnings for low health (`Hero.java` `damage()`, `HEALTH_WARN` and `HEALTH_CRITICAL`) are short sounds in the middle of the range, and louder the worse the hit is. Borrowed: a warning must work on the smallest speaker. Rejected: two sounds for two depths of trouble; the red edge of the screen already says how deep.
- **Don't Starve Together** (wiki "Health": the meter beats and the edge of the screen reddens when it is low): the same pair as ours, a sound and a colour, so neither carries it alone.
- **Brogue CE** and **Dungeon Crawl Stone Soup** have no sounds of their own (`sound.h` in DCSS plays files the player brings): nothing to borrow.

## Solo

One offline player hears the same files. `test_los_rincones_solo` already holds that a lone player who bleeds is told so; a new test there reads the very sound they get and holds that its beat has a part over 250 Hz.

## Risks

- **Nobody has listened to them yet**, on a laptop or anywhere: they are measured and their pictures compared with the old ones.
