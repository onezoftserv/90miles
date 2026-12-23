# Design: que-la-musica-respire

*Que la música respire*: let the music breathe. It is what the one with the clave tells the one with the trumpet.

## Decisions (each with its reason)

- **D1 A landing is told in the order it is seen.** On the frame in which a crossing ended, `arrival`, `act_change` and `skill_up` all began, under a black screen. Now the vessel lands under the dark. As the picture comes (`ScreenFade.hides`) the row shows the act's name, and `act_change` with it. `skill_up` waits `skill_after_act_s` (3 s) more, or only for the picture when the act is the same. `JourneyRow` counts its four seconds from then, too: before, the dark ate a part of them. The three seconds are counted from the name on the row and not from a sound, so the level never depends on what another listener played. An old raft that comes apart keeps its own second.
- **D2 The landing that wins has only its tune.** `landing_tune`, `arrival` and `skill_up` were three short figures in C, one over the other. The list asked `RunSounds` to be quiet on the last crossing. The code says something finer: on that crossing a party can be on two vessels, and the first to land has not won yet. So `RunSounds` asks whether the run is over (`session.run_over`), which the shell has settled by then. Whoever lands first on that shore still hears `arrival`. The level is not told either: the HUD goes with the run, and the summary has the skills.
- **D3 A level at any other time is heard as before**, one frame later. It is news from the moment it is won, so the libreta's page of it stays quiet while it waits. Whoever falls before it is told hears nothing of it.
- **D4 The jukebox looks at the boats before it begins.** Every peer has the clock of each boat and the loop of its lap. `PatrolForecast` now also says how long until one comes over the horizon (`seconds_to_horizon`) and how long until its lap comes within a distance (`seconds_to_reach`). `Vitrola` does not begin a tune with less than `quiet_before_s` (30 s) before the first, or less than `heard_after_s` (20 s) before the second. It does not wait for a boat only because it is here: with two boats one always is, and the calm music would be gone. As the way clears it begins at once, for its rest is over already.
- **D5 30 s and not the 40 s of the list.** Half a minute of a tune is worth hearing, and with two boats, which come up a minute and a half apart, ten seconds more of waiting left hardly any room. The second question (the lap) was not on the list. The replays showed it to be the other half of the scraps: a boat far off is no reason to wait, and twelve seconds later its lap brought it near.
- **D6 A tune stopped before 20 s was not heard.** It gives back its turn, so it may be the next. This is what makes the island's own tune the first one that is heard whole.
- **D7 A march that is wanted again goes on.** `keeps_place_s` (60 s) in the sound bank, on the march and the conga: `AudioManager` lays the loop down where it was and frees it only after that. A silent one counts as not playing for whoever asks. The end of the run frees it, so nobody's place goes over to the next run. The tunes and the radio's programmes keep none: `Vitrola` and `WorkRadio` count their length from the first bar.
- **D8 The march waits only for a boat that is coming.** The list asked for twelve more seconds of march after every boat. Built so and heard in the bot's run of an hour (seed 3, alone), it made one entry less and 228 s more of march: the breathing space after a boat was gone. The gaps of ten seconds that it was meant for came from logs whose clock ran six times slow: they were gaps of a minute, and D7 serves those. So `DangerMusic` asks `PatrolForecast` whether a boat is heard again before `patrol_hold_s` (12 s) are over. If one is, the march goes on at its lowest step. If none is, it ends with its boat.
- **D9 The conga eases when nothing is near.** A threat of the island's kind (`island_states`) farther than 15 tiles is far. After 75 s of only that, the conga goes down to half in ten seconds, and is whole again on the frame in which anything comes near. It stays the conga and keeps its turn: the march is in another key and time, and a danger is always heard. The list said that searching guards held it for minutes. The logs say otherwise: a shark that circles close by, which is near, and crabs of a raid that wait where the light ends, twelve to thirty tiles away. So it is worth less than the list hoped: in four runs it eased once, for 22 seconds. It stays because it costs little, and because a player who hides from a long search on a big island hears more of it than a bot that never waits.
- **D10 The all-clear waits half a second** (`one_moment_s`, the moment `GuardWord` already used), and is dropped if any boat of the island is on alert, searching or chasing by then. The alarm never waits. A boat that waits for its squad (docked) is not hunting by itself. Two boats that give up together are one all-clear. `sea_shut` and `rowed_off` take its place as before.
- **D11 The loudhailer says three things.** The cutter has five lines, three seconds apart, and one file. The takes of a step are the same recipe varied, and a voice that says the same words a little higher is worse than one that repeats them. So a recipe may now write out what its other takes say (`said`), in the same voice, as long and as loud. `las-tomas` held that a signal has no takes, and this is the exception, for it is the one signal that talks. The island's `patrol_alert` and `patrol_calm` stay one file each: what matters there is to know them at once.

## What is heard, before and after

The bot played the same runs with the sounds of this morning and with these, with every sound written down on the game's own seconds. The runs that could be compared to their end were the same to the second and to the last thing in the bag, for the sounds change nothing. A scrap is a tune cut before its twentieth second. Two of the runs were stopped before their end, one before the change and one after it, and are compared as far as both go.

| Run | Island tunes begun | Whole | Scraps | Seconds of them | March: entries | From its first bar | Seconds of march | Conga: from its first bar | Seconds eased |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| seed 2, alone, whole | 13, now 10 | 5, now 6 | 4, now 1 | 554, now 546 | 10, now 10 | 10, now 5 | 218, now 220 | 5 of 5, now 3 of 5 | 0 |
| seed 3, alone, whole | 32, now 24 | 9, now 9 | 17, now 9 | 988, now 937 | 20, now 19 | 20, now 7 | 374, now 385 | 15 of 15, now 7 of 15 | 22 |
| seed 11, alone, its first 1456 s | 15, now 10 | 5, now 5 | 7, now 2 | 542, now 501 | 8, now 8 | 8, now 4 | 122, now 122 | 4 of 4, now 4 of 4 | 0 |
| seed 5, four players, its first 3868 s | 27, now 14 | 9, now 9 | 14, now 2 | 852, now 766 | 24, now 22 | 24, now 4 | 437, now 447 | 15 of 15, now 11 of 15 | 0 |

- **The scraps went from 42 to 14**, and those that the march made from 28 to 2. What is left are tunes cut by nightfall, a squall, a launch or a danger, and two where the player walked into a boat's reach meanwhile: the forecast counts on a player who stays where they are.
- **As many tunes are heard whole**, and one more. The seconds of music are 6 % fewer, 1 to 10 % by the run. What is gone are the scraps and a few pieces of half a minute.
- **The march starts from its first bar 20 times and no longer 62** in these runs, and lasts as long as before.
- **The conga starts over less, and hardly ever eases**: 22 seconds of it in one of the four runs. The other long dangers had something near them. See D9.

How much of each island tune was heard, in seconds, each time it was begun:

| Tune (its length) | Seed 2 | Seed 3 | Seed 11 | Seed 5 |
| --- | --- | --- | --- | --- |
| `music_night` (64 s) | 65, 3, 63; now 65, 63 | 41, 3, 8, 17, 2, 31, 16, 8; now 41, 8, 8, 17, 65, 31, 16, 8 | 65, 3, 45, 1; now 65, 30, 45, 1, 65 | 6, 65, 40, 64; now 65, 40, 64 |
| `music_night_criolla` (66 s) | 6; now none | 8, 66, 66; now 66 | 30, 66; now none | 4, 5, 54; now 54 |
| `tune_coast_cay` (73 s) | 21 | 29, 52; now 29 |  | 5, 3; now none |
| `tune_final` (77 s) | 35 |  |  |  |
| `tune_lighthouse` (75 s) |  | 4, 1; now 4 |  |  |
| `tune_mangrove` (81 s) |  | 82, 9, 21 | 79, 14 |  |
| `tune_pregon` (80 s) | 73; now 77 | 14, 64, 80; now 64, 47 | 64 | 12, 17; now none |
| `tune_reef` (71 s) | 55 |  |  | 72, 69, 25 |
| `tune_rocky` (77 s) | 77, 15 |  |  |  |
| `tune_sandbar` (70 s) | 3; now 70 | 3, 70, 6; now 70 | 3, 70; now 70 | 3, 4, 14; now none |
| `tune_siesta` (80 s) |  | 14, 0; now 13 | 14, 14; now none | 2, 80; now 80, 18, 80 |
| `tune_storm` (66 s) | 67 | 64, 67, 64 | 67 | 67, 67, 2, 65 |
| `tune_sucu` (73 s) | 71; now none | 5, 9; now 9, 71 | 6; now none | 7, 22, 5, 74; now none |
| `tune_wreck` (63 s) |  | 63 |  |  |

At a landing, before: seed 2 said `skill_up` and `arrival` at 628.3 s, `arrival` and `act_change` at 857.0, and `skill_up`, `landing_tune` and `arrival` at 1802.0, each time in one frame. Now it is `arrival` at 628.3 and `skill_up` at 632.7, `arrival` at 857.0 and `act_change` at 861.4, and `landing_tune` alone. (The bot's frame is twice as long as the longest step a fade takes, so its dark lasts twice as long as a player's.)

The scripts in the list's folder give the same picture from this morning's logs. There every run opens with 2.6 s of `tune_sandbar` and then the march. Those logs were written with the ear's clock six times slower than the run's, so their seconds are not used here.

The real loop of the first island, fifteen minutes by day, the old rules and the new ones (seconds of each tune in the order they came):

| Where the player stays | Boats | Before | Now |
| --- | --- | --- | --- |
| Beside the raft | 1 | 2, then 14 and 76 by turns | 70 whole, 73 whole, 76, 70 whole |
| Where the run begins | 1 | 2, then 31 and 61 by turns | 31 and 61 by turns |
| Where the run begins | 2 | 31, ten times | the same |
| Beside the raft | 2 | 2, then 14, ten times | none |
| Beside the raft | 3 | 7, fifteen times | none |
| Where the run begins | 3 | 2, then 1, fourteen times | none |

## Left out

- **A jet-ski's rounds.** It keeps hours and its clock stands outside them, so there is nothing to count on, and a tune could wait for ever. It can still cut one.
- **Tunes that go on where they were cut.** A tune is a piece with a beginning, and its length is counted from there.
- **A calm tune under the march, softly.** Two pieces in two keys.
- **The notice of a level** on the HUD still comes up as the level is won, so the dark of a landing (about a second, and over two with a line of the libreta) takes a part of the time it stays. It was so before, it is a line of the HUD, and it was not on the list.

## Reference games

- **Shattered Pixel Dungeon** (`Music.java`: `play()` and `playTracks()` ask first whether what is wanted is what plays, and then only bring its volume back; `fadeOut()` calls what comes next when the fade is over; `Ghost.Quest.process()` and `CorpseDust.dispel()` use it so that the calm music comes after the tense one): borrowed, a score that is still there is not begun again, and one piece ends before another begins. (`SewerLevel.playLevelMusic()`: the tense track plays for as long as the quest is on, near or far): rejected for the conga, which has a near and a far. (`Hero.earnExp()`: `levelUp` is noted in the loop and the sound comes once after it): borrowed, a level is noted and told in its turn. Rejected: that `reset()` drops the old track, so the calm one starts from the top after each fright.
- **Brogue CE** (`Combat.c`, `rogue.heardCombatThisTurn`: "you hear combat in the distance" once a turn, however many fight): borrowed, one all-clear for all the boats of a moment.
- **Dungeon Crawl Stone Soup** (`delay.cc`, `interrupt_activity()`: `interrupt_block` lets nothing interrupt an interruption, and the message of what happened is brought out before anything else is asked): borrowed, the news of a landing one by one, and an alarm that nothing talks over.
- **Don't Starve Together** (wiki "Hound/DST", `docs/REFERENCE_DST.md` "Hound waves": the warning grows and comes before the fight): borrowed, what is coming is known some time ahead, and here it is the calm music that knows. Rejected: a louder warning. The horizon has its motor already.

## Solo

One offline player hears all of it, and hears it most: with nobody to wait for, all the news of a landing falls in one frame, and the cut tune is in the first ten seconds of every run. Every test of the lone player runs with exactly one, offline, on the real sandbar with its real boat.

## Risks

- **An island with three boats has no calm music.** Three or four players get three boats on the first islands, one a minute, and no tune of over a minute has room. Before, they heard its first bars, again and again. With two boats it depends on where one stays: beside the raft there is no room either. The islands with fewer boats and the sea have theirs.
- **A boat that changes its mind.** One that sees somebody leaves its lap, so a tune begun in its absence can still be cut, and a march held for it lasts twelve seconds at most.
- **The place of the conga.** A second danger within a minute goes on from the middle of the piece. That is what was asked for, and the first bars of it are no longer the sign of a danger: `patrol_alert`, the whistle and the eye are.
