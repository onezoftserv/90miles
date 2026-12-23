# Design: la-vitrola

A *vitrola* is the jukebox in a Cuban bar: somebody feeds it a coin, it plays one song, and then it is quiet until the next coin.

## What was measured

Six bot runs written down with `tests/manual/sound_log.tscn` (seeds 2, 5, 7 and 11 attentive, 2 novice, 3 rusher), before and after. The bot's runs came out the same to the second, so the music changed nothing in them.

| | before | after |
|---|---|---|
| Music, share of a crossing | 5 to 15 % | 70 to 81 % |
| Music, share of the time ashore | 58 to 70 % | 62 to 74 % |
| Longest stretch without any | 80 to 346 s | 56 to 101 s |
| Different pieces heard in a run | 4 | 14 to 19 |
| The work radio | 197 to 588 s of one song | 60 to 189 s, three programmes |

Ashore the share hardly moves and what fills it does: the radio's one song and the danger made most of it before, and now half is the island's.

## Decisions (each with its reason)

- **D1 One tune, then quiet.** A loop that goes round all day is what a player turns off. A tune plays once through and rests 70 to 130 seconds ashore by day, 40 to 80 at night and 10 to 20 at sea, where a crossing lasts two minutes at most. The birds, the surf and the steps are heard in between.
- **D2 The place has a sound.** Each chain family has a tune of its own, and it comes first on landing, so an island is known by ear. Three more tunes suit any island, so a long stay is not two songs.
- **D3 One table.** `vitrola_tuning.tres` says which tune goes where. A new kind of island is a row, and a check names a family with no tune.
- **D4 Turns, in the bank.** Whole pieces cannot be laid over each other, and the exceptions had begun to pile up in each node (the danger silences the patrol, either silences the night, the danger and the patrol silence the radio). Now a score's entry says its turn and `AudioManager` lets only the highest be heard. The others wait paused, so a radio goes on from where it was. A party so far off that it is hardly heard silences nobody (`turn_level`).
- **D5 The island's tune goes over the work radio.** First it was the other way round, and a bot that works all day heard 588 seconds of radio and 28 of its island. The radio fills the tunes' rests instead.
- **D6 The radio has three programmes.** One 48-second guaracha was the most repeated music of a run. A soap opera with no words and a ball game by the band in the stands join it: two things a Cuban radio always has on. The seed picks the first, so two runs do not begin alike, with no dice drawn.
- **D7 A tune that was cut does not go on.** After a chase the run is somewhere else in its mood: 25 seconds of breath and another tune, rather than the last bars of the old one.
- **D8 The storm's tune by weather.** A squall changes what everybody is doing, on any island, so it has the storm key's tune until it passes.
- **D9 Each peer its own.** Two players of a party may be in different places, and the dice are not shared, so they may hear different tunes. Nothing is sent, and nobody has to agree on a song.

## Reference games

- **Shattered Pixel Dungeon** (`SPD-classes/.../noosa/audio/Music.java` `playTracks`; `levels/SewerLevel.java`, `PrisonLevel.java`, `CavesLevel.java`, `CityLevel.java`, `HallsLevel.java` with `*_TRACK_LIST` and `*_TRACK_CHANCES`; the `*_TENSE` track while a quest is under way or the amulet is carried). Borrowed: a list of tracks a region, the region's own theme first. Rejected: tracks one after another with no rest, and leaving a track out by chance.
- **Brogue CE** and **Dungeon Crawl Stone Soup** (`reference/`): no music.
- **Don't Starve Together** (wiki "Soundtrack/DST"): work music, danger music and boss music change with the season and the place (cave, ruins, lunar island), and sailing has a piece of its own. Borrowed: the place decides the calm music, the sea included; music that comes with work (our radio). Rejected: calm music only while working, since our days at sea and our walks had nothing.

## Risks

- **Nobody has listened to it in a run.** Levels, loops, coverage and rests are measured. The owner's demo page has every piece.
- **Size.** 18 files, 14.6 MB, on a game that ships its art and sound in one pack.
