# Design

Found while reading what four whole runs of the bot sound like with all of the music in place (`tests/manual/sound_log.tscn`, seeds 2, 3, 5 and 7, alone).

- **D1 Down as it came up.** The warning climbs from `motor_low_db` to `motor_high_db`, steadily in dB. The first `motor_settles_s` of the lap go back the same way, and the louder of that and the boat's own distance is what is heard. So a boat near by is not touched, one that sails towards the player takes over where the two meet, and one far off dies away.
- **D2 Six seconds.** The warning is a sign and is right to be loud wherever the player is. What follows is a boat that rounds the point, and has to be over before anybody wonders where it is. The cutter that has lost them takes four seconds (`cutter_fade_s`), but that is a boat that goes away.
- **D3 Read from the boat's clock.** `route_t` is synced and runs on from the warning into the lap, so every peer works it out for itself, a joiner too, and `PatrolSwell` goes on keeping nothing. A boat that sees somebody leaves its lap, and then its distance alone counts: it is a hunt, and the player should hear where it is.
- **D4 The march is left as it is.** It goes out over the two seconds of its own fade, and what it says in the warning is "a boat comes", at half its level.

## Heard in whole runs

| Run of the bot, alone | The motor cut from its loudest to nothing, before | With the change |
| --- | --- | --- |
| seed 2, 2111 s | 4 | not run |
| seed 3, 2733 s | 11 | 0 |
| seed 5, 2582 s | 6 | not run |
| seed 7, 3096 s | 13 | 0 |

The two runs made again are the same to the second and to the last thing in the bag.

## What the reference games do

- **Shattered Pixel Dungeon** (`SPD-classes` `Music.java`, `fadeOut()` and `update()`): a score that ends goes down over a time that whoever ends it gives, and a second fade that begins in the middle of a first goes on from where that one was. Borrowed: nothing loud goes out without its time, and the way down begins from the level it had.
- **Dungeon Crawl Stone Soup** (`dat/dlua/lm_tmsg.lua`, `range_adjectives` and `player_distance()`): a portal's bell is told as near, distant or very distant by where it is from the player, at every message. Rejected for the warning itself, which is for everybody on the island and has no place yet; kept for the lap, where the distance has the last word.
- **Brogue CE** (`Combat.c`, "you hear combat in the distance"): what is out of sight is told once and has no end of its own. Not borrowed: a motor that is only told to begin is the fault mended here.
- **Don't Starve Together** ([Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST), in `docs/REFERENCE_DST.md`): the growls that get louder end in the hounds themselves, who are there. It is where our swell comes from, and its end is what ours lacked: our boat is often over fifty-six tiles away when the warning is over, where its motor is silent.

## One player

With exactly one offline player it is the same, and most heard: on the first beach they have one boat, and it comes round every three minutes.
