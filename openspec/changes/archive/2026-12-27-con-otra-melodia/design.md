# Design: con-otra-melodia

*Con otra melodía*: to another tune. It is said of somebody who comes back with the same story and tells it nicely.

The names used here: the **punto** is `sea_day_punto`, beside `sea_day`; the **nengón** is `sea_night_nengon`, beside `sea_night`; the **trova** is `music_night_trova`, the third song of the night ashore; the **domino** is `music_lobby_domino`, the lobby's. The **conga** is whichever of the danger's two tunes has the turn, and the **march** whichever of the patrol's two (`otra-conga`).

## Decisions (each with its reason)

- **D1 The four pieces are as their composers left them.** Not a note was changed. In the bank each stands beside its sister with the same bus, turn and fade. Each was looked at as a picture and measured in the bank (integrated, LUFS):

  | Piece | Length | In the bank | Its sister |
  | --- | --- | --- | --- |
  | `sea_day_punto` | 93 s | -26.8 | `sea_day` -26.8, 92 s |
  | `sea_night_nengon` | 111 s | -29.1 | `sea_night` -29.5, 78 s |
  | `music_night_trova` | 98 s | -31.7 | `music_night` -31.8, 65 s; `music_night_criolla` -30.7, 66 s |
  | `music_lobby_domino` | 165 s | -23.6 | `music_title` -20.8, 96 s |

  The domino is 2.8 under the title because people talk over it. The key each is in stands beside it in the bank, worked out of its score, so that the short tunes that follow the key (`a-tono`) follow these too.
- **D2 The lists of the sea and of the nights go round** (`Vitrola._told`). `otra-conga` gave a place with more than one tune another opener each run, and drew the rest with dice. That is right for an island: one lands there once, and it has its own tune and others that suit any place. It is not right for the sea. A run crosses it five to eight times, and one tune fills a crossing. With the opener of the run at each push off, all the crossings of a run by day would have the same tune again, and the second one would be heard only by whoever sails for longer than a minute and a half. So the number of the run says with which tune a list begins, and from there each list goes on by itself: the next crossing by day has the next tune of the day. The day, the night and the squall count each their own. One count for all of them would give a run whose crossings alternate between night and day the same tune every night.

  The first crossing of a run is by night in every run that was logged. It has `sea_night` in one run and the nengón in the next.
- **D3 The three songs of the night take turns in the same way.** Run one begins with `music_night`, run two with the criolla and run three with the trova, and the second night of a run has the one after its first. No dice. Until now each night opened anew with the song of the run, and the other one came only where a night had time for two. In the runs below that was 979 s of `music_night` and 130 of the criolla.
- **D4 What was not heard has not had its turn.** `que-la-musica-respire` said it of a tune that another music stops within its first twenty seconds. Now it holds for one that a landing, dusk or a squall stops as well. The tune that starts as the shore comes up is the one that opens the next crossing. It is also how a run of three short crossings does not go through a list that nobody heard.
- **D5 At sea the tune waits; ashore it still stops** (`Vitrola._wait`). `AudioManager` can do it already: a loop that is still asked for while a higher turn plays fades out, stands where it was and comes back from there. The jukebox only has to go on asking. `que-la-musica-respire` decided that the calm tunes keep no place, because `Vitrola` counts a tune from its first bar and would have cut one that came back in the middle. That reason was the count and not the taste. So the count stops too: the seconds left run only while the loop is heard, its fade included, and what is left when the shark has gone is what the tune still has to say. A rest that a danger falls into waits in the same way.

  Ashore the old rule stays. A march there may last for minutes, the conga and the march follow one another, and a tune taken up after all that is a scrap of one. At sea it is five seconds of conga.

  With fewer than `sea_least_s` (8 s) left, the tune is over. Nobody needs its last bar brought back.
- **D6 At sea one sees it go** (`sea_calm_after_s`, 3 s). Ashore the danger holds for ten seconds after the last threat and for eight at least, because a guard who has lost somebody may find them again, and music that stops and starts at every bush is worse than either. At sea the threat is a fin, and one is warned of it. It strikes, or is shooed, and has gone. The two seconds of its strike (`shark_linger_s`) are still danger. Three more are enough for the last bar. So the wait stands for both numbers there. Two things come back, and they stay one danger:
  - *The hammerhead.* While somebody is in the water it bites, swims round the raft for eight seconds and comes again. With three seconds of calm the tune would say to a swimmer that it is over, eleven seconds before the next bite, and it would say so after each one. So what it does between two bites (`water_states`) is as much of a threat as its stalk, for as long as anybody swims. Once all are aboard it is none.
  - *The next fin.* Every peer has the plan of the crossing. If its next shark will be warned within eight seconds (`sea_next_fin_s`, as long as `sea_least_s`), a danger that plays goes on until then. The tune would be back for a few bars, and cut again. So two fins with eleven seconds or less between them are one conga, as they nearly always were with the ten seconds of before. Whoever wonders why it does not stop is told that another one is coming, and it is true. No danger begins before there is a fin.
- **D7 What was after them stays behind, both ways** (`DangerMusic._start_calm`). The list asked for the push off. The landing is the same thought: a shark does not come ashore, and with the hold of an island its conga played on for up to ten seconds of the beach. Both times the danger, the hunt and the held march go to nothing at once, as in the first moment of a run, and the fade of the bank takes them out. Whose turn it is among the tunes is left as it was. Whatever is engaged where they arrive starts the danger again in its usual 0.4 s.
- **D8 The cutter has the march, and not the hunt.** The hunt says "they look for you and do not have you", and that is what the cutter's call says too. There are four reasons against it.
  - *It is a boat of the coast guard.* The march has meant that since the first island, and one voice for one thing is what makes it a warning.
  - *It has to grow.* The call lasts `lead_s` (8 s), and in that time they choose between the paddle and the rope. The motor grows with it. The hunt has one level and comes in whole.
  - *It is too soft.* In the bank it is 3 to 4 LU under the two marches (-27.5, beside -24.8 and -23.3), with bars for three instruments in it, and it would lie under the motor and the loudhailer for all of a pass, which lasts 13 to 23 seconds.
  - *It would leave the chase with nothing.* The hunt is followed by the conga, and the chase is 5 s long. The siren says already that one began. A change of tune in the same second would be two things for one moment.

  So the march goes from its first step to its last through the call, stays whole (`patrol_cutter_level`) through the light and the chase, and stops as the cutter stops caring. It is read from the pass (`CrossingCutter.phase`), which every peer has, by the same four steps as a boat's distance ashore. The American cutter has a motor and a siren of its own (`lo-que-trae-la-mar`) and the same march: to the raft it is the same thing. A shark's danger silences it as it does ashore. The cutter's window takes the other beats out of a plan, so what can fall into its call is the end of a shark that came just before, or one that the blood of a fish draws (`CrossingTroll.draw_shark`).
- **D9 Losing it is a sigh, and a pass is not.** `lost_them` is what is heard ashore when a chase is given up, and its caption, "Nos perdieron", is true here. It plays the moment the phase turns to LOST. Ashore it waits a second and a half, for another guard may still be running. No signal and no alarm falls into it: the loudhailer has no line for a loss, and the motor only begins to fade. It does not have the moment to itself, for a cutter is mostly lost by paddling. In the two logged chases that were lost it lies over the strokes of the paddle, one every 0.8 s, and a footstep, and stands 24 and 25 dB clear of all that sounds with it (`run_mix.py`). A pass that saw nobody ends with the march going out. Nobody was lost, so nobody lost them. Somebody who joins later hears nothing: the first look only seeds, as with every change this listener follows.
- **D10 The lobby has its own loop, and it is the shell's** (`SoundBank.lobby_music`, `GameShell.play_shell_music`). Only one flow of the shell has it, the lobby's, and that one is the host's, the guest's, the lobby that is still opening and a rematch's alike. Every other menu has the title's, so the way back crosses by itself, whether one leaves, is sent out or loses the host. The two fades are the same 2.5 s, and the levels of the two always add up to one. A guest who has not closed the summary yet keeps its theme until they go to the boat.
- **D11 It is read second.** The lobby is one press from the title, and its file is the longest of the bank. Reading it takes 12 ms on the machine of this change, which is most of a frame, and more on a small one. It is now read right after the title's, on the thread that reads them all (`SoundWarmer`).
- **D12 The volume bar needs nothing here.** The list was afraid that Ajustes, opened in the lobby, would have no music to judge by. It cannot be opened there. Its two doors are the title and the pause menu of a run. In both the music that plays is what it was.
- **D13 The recorder counts a listener's seconds as the game's** (`tests/manual/sound_log.gd`). The bot plays with the engine's clock turned up six times. `EarClock` takes that for a party asleep and gives every listener a sixth of each frame. So every gap, rest and fade lasted six times too long in the logs, and `otra-conga` and `la-mar-con-lo-suyo` had to patch a copy of the game to get true numbers. Now the recorder puts the clock back to one while the nodes of a frame take their step, and up again after the last of them. Nothing of the game knows. Its header says what it counts and which older logs do not.
- **D14 A crab has the beach's** (`_riding` in `DangerMusic` and `Vitrola`, `riding` in `RunSounds`). Whoever walks as a crab is ashore beside somebody who stayed, though the friend they had watched may have sailed. `la-mar-con-lo-suyo` decided that they hear the patrol of that beach. A cutter's march would have broken it at once: for a quarter of a minute the music would say that a boat is coming to a beach where none is. So to these three listeners a crab rides no crossing. It has the island's tunes and beds, its danger, and its boats with their march, all measured from where the crab is. Of a cutter out there it has neither the march, the motor, the voices nor the sigh. A ghost who is no crab hears with the friend they watch, as before. `la-mar-con-lo-suyo` had left them the friend's crossing with its motor over the beach's boats; its two rules and "Whoever watches hears" are brought up to date here.

## How often each is heard

A small script played ten runs in a row of one install, with the lengths and the rests of the data, over the crossings, the nights and the louder music of the five logged runs below, each run twice, with the rule of before and with the rule of now:

| Tune | Before: seconds, crossings it opened | Now |
| --- | --- | --- |
| `sea_day` | 2111 s, 32 | 1209 s, 15 |
| `sea_day_punto` | none | 1213 s, 15 |
| `sea_night` | 1166 s, 30 | 903 s, 16 |
| `sea_night_nengon` | none | 929 s, 16 |
| `music_night` | 1148 s | 872 s |
| `music_night_criolla` | 1171 s | 772 s |
| `music_night_trova` | none | 667 s |

Of the tunes of the sea that were heard for twenty seconds or more, the next one of the same list was the same again 40 times of 40 before, and never in 42 now. Of the songs of the night, 13 times of 29 before, and never in 29 now. In all ten runs the first crossing is by night: before it opened ten times with `sea_night`, and now by turns.

## What a crossing sounds like now

Five whole runs of the bot with the change, and the same five without it (commit 583d61f8e), all with the recorder of D13. Each pair was the same to the second and to the last thing in the bag, for the music changes nothing. Three are played with care and alone, one with care and with four players, who lose, and one by a novice and a friend. The logs that `que-la-musica-respire` left on 23 December tell the same story as the runs without it: a shark is 12 s of conga, and the sea's tune is gone for 25 more.

Some crossings, in seconds from the push off:

| Crossing | Before | Now |
| --- | --- | --- |
| seed 3, first, 66 s, two sharks | night tune 4 to 16, conga to 33, nothing to 58, night tune from its first bar to 66 | night tune 4 to 16, conga to 26, night tune goes on to 66 |
| seed 3, second, 82 s, a shark and the cutter, which chases them and loses them | night tune 4 to 24, conga to 36, nothing to 61 with the cutter there, night tune from its first bar to 81 | nengón 4 to 24, conga to 29, march 30 to 43, the sigh at 43, nengón goes on to 81 |
| seed 11, second, 61 s, pushing off with somebody looking for them, a pass of the cutter | the hunt of the beach 0 to 9, day tune 14 to 61 with the cutter there | nengón 4 to 9, dawn, day tune 14 to 21, march to 37, day tune goes on to 61 |
| seed 11, fourth, 94 s, a shark | night tune 4 to 23, conga to 35, nothing to 60, night tune from its first bar to 94 | nengón 4 to 23, conga to 28, nengón goes on to 94 |
| seed 11, sixth, 150 s, two fins thirteen seconds apart, a squall with a third, and a cutter | day tune 4 to 18, conga to 48, nothing to 71, storm tune to 89, conga to 101, nothing to 126, storm tune to the end | punto 4 to 18, conga to 40, dusk, night tune 45 to 66, storm tune 71 to 89, conga to 94, storm tune to 118, march to 134, storm tune to 147 |
| seed 2, sixth, 150 s, a danger behind them, two sharks, a squall and a cutter | conga of the beach 0 to 10, nothing to 35, night tune to 54, conga 54 to 66, nothing to 90, conga to 102, nothing to 127, storm tune to the end | nengón 4 to 54, conga to 59, nengón to 66, storm tune 71 to 90, conga to 95, storm tune to 117, march to 134, storm tune to 147 |

In all of them together (31 crossings, 3064 s):

| | Before | Now |
| --- | --- | --- |
| Some music is heard | 2198 s | 2635 s |
| The sea's own tunes | 1827 s | 2301 s |
| Conga at sea | 370 s in 29 times, 12.4 s for most of them | 164 s in 25 times, 5.2 s for most of them |
| March at sea | none | 169 s |
| The sigh | none | 2 |

What each run hears of the calm tunes, in seconds, and in brackets how many times one was begun from its first bar:

| Run | `sea_day` | Punto | `sea_night` | Nengón | `sea_storm` | `music_night` | Criolla | Trova |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| seed 3, alone, 2733 s | 239 (5), now 184 (3) | 90 (1) | 93 (5), now 124 (2) | 58 (1) | 58 (1), now 41 (1) | 128 (5), now 26 (1) | none, now 103 (4) | none |
| seed 11, alone, 1976 s | 225 (5), now 120 (2) | 106 (3) | 115 (3), now 84 (2) | 103 (3) | 42 (2), now 55 (1) | 211 (5), now 133 (3) | none, now 30 (1) | 48 (1) |
| seed 2, alone, 2111 s | 217 (3), now 158 (2) | 42 (1) | 180 (5), now 132 (2) | 116 (3) | 22 (1), now 55 (1) | 130 (3), now 68 (2) | 5 (1), now 64 (1) | 14 (1) |
| seed 5, four players, 6341 s | 190 (5), now 154 (2) | 90 (1) | 81 (4), now 63 (2) | 62 (1) | none | 321 (6), now 158 (3) | 80 (4), now 140 (4) | 123 (3) |
| seed 5, two novices, 2511 s | 192 (6), now 148 (2) | 106 (2) | 100 (5), now 125 (2) | 26 (1) | 73 (3), now 59 (3) | 189 (4), now 130 (2) | 45 (1), now 61 (2) | 59 (2) |

- **The sea is not without quiet.** After a tune that has played to its end there is still a rest of ten seconds or more, and the first five of each crossing. What is gone is the hole after each danger.
- **The shore is as it was.** Conga, hunt and march play there for as long as before, to the second, in each of the five runs.
- **Three times in the 31 crossings a tune began in the last ten seconds**, and twice before the change. That tune opens the next crossing (D4).

## Left out

- **A list for the squall at sea.** There is one tune for it, and no second one was written.
- **The turn of the lists kept with a run that is left for later.** Whoever comes back to a run hears each list by the number that the run has then, as they do the first beach: from the tune it began with, or from the one after it if another run was counted meanwhile. To go on from the last one heard would take one more thing in the save, for which of two tunes comes first.
- **No tune begun just before a landing.** `que-la-musica-respire` holds a tune back when a march is about to stop it. The same could be asked of a landing. But a crossing's end is moved by what happens on it, and a tune that has begun says that the shore is not here yet.
- **A sigh for a pass** (D9) and **the hunt for the call** (D8).
- **What a friend's raft says of itself, to a crab** (D14): its boards, its ropes, a swell that is coming. Those are other listeners' (`SeaSounds`, `SeaSigns`, `WorldSounds`), they were so before, and nothing here is laid over them.

## Reference games

- **Shattered Pixel Dungeon** (`Music.playTracks(tracks, chances, shuffle)`: two lists are the same if one is the other begun at another place, "identical or merely shifted"; `SurfaceScene.create()` begins with `THEME_2` the list that `TitleScene.create()` begins with `THEME_1`): borrowed, the list that goes round and is begun elsewhere. (`Music.play()` and `playTracks()` both call `reset()`, so when `SEWERS_TENSE` ends, `SewerLevel.playLevelMusic()` starts the sewers' list from its first track again): rejected, it is what our sea did. (`Ghost.java`: as the ghost's quest is taken the music goes out over a second, `Music.fadeOut(1f, ...)`, and only then does the other begin): rejected for the lobby, where the two cross. (`TitleScene`, `RankingsScene`, `JournalScene`, `ChangesScene` and `WelcomeScene` ask for the same list, so it goes on from one to the next): borrowed, every menu but the lobby has the title's. It has no lobby.
- **Brogue CE** (`RogueMain.c`, `startLevel()`: a monster that tracks the player's scent and has a way to the stairs gets `STATUS_ENTERS_LEVEL_IN`, the turns that its walk there takes, 150 at most, and then comes down behind them, from however far it was): rejected, and it is why D7 can be so plain. There a chase goes on through the door. Here nobody swims after a raft. (`Monsters.c`, `updateMonsterState()`: who tracks a scent and has lost it goes back to wandering on that very turn, with no wait): borrowed for the cutter, whose march stops as it loses them. It has no music.
- **Dungeon Crawl Stone Soup** (`mon-behv.cc`, `shake_off_monsters()`: somebody who has slipped away is remembered for a little while, `foe_memory` cut to 50, so that a monster still comes to where they were): borrowed for the fin's three seconds, a short memory in place of the long one. It has no music.
- **Don't Starve Together** (wiki "Soundtrack/DST", as `la-vitrola` read it; `docs/REFERENCE_DST.md` has no entry on music): sailing has a piece of its own. Borrowed then, and now it is two and two. A wave of hounds is announced by growls that grow ([Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST), in `docs/REFERENCE_DST.md`). Borrowed again: the march grows through the cutter's call.

## Solo

One offline player has all of it but the lobby: the tunes in turn, the sea that keeps its own, the march and the sigh. Nothing here asks for a second player, and nobody else's ears change what is heard. The cutter's chase is won alone with one paddle, as before. A run begun alone never asks for the lobby's tune, and a test goes from the title through a run and back to say so. Every other rule has a test with exactly one offline player, on real crossings with a real shark and a real cutter.

## Risks

- **Nobody has listened to it.** The pieces were judged by their notes, their numbers and their pictures. Whoever plays it first with the sound on should hear three things: the nengón under the oars, a tune that comes back after a shark, and the march over the cutter's motor.
- **The march over the motor.** Both are of the coast guard and both grow through the call. In the mix of a logged pass (`run_mix.py`) the two are as loud as each other, -25.5 and -25.4, nothing clips, and the loudhailer and the siren stand 21 dB clear. If it is too much all the same, `patrol_cutter_level` is the number to turn.
- **A tune taken up in the middle of a bar.** It stops where the fade ends and goes on from there, not at a phrase. It comes back over three seconds, so the ear is given a tune and not a cut.
- **The nengón falls asleep.** In the middle of the piece the oar stops and the tres with it, for a joke. Somebody who does not know it may take the bar of silence for the end.
- **A run of the bot is no player.** It was chased and lost twice by the cutter in 31 crossings, was never quicker than it had to be, and sat in no lobby.
