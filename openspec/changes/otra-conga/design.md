# Design: otra-conga

*Otra conga*: another conga. It is what the street asks for when the band thinks it has finished.

The names used here: the **conga** is `music_danger`, the danger's tune until today; the **mozambique** is its new sister; the **hunt** is `music_hunt`, for people who look for you; the **march** is `music_patrol` and the **retreta** its new sister, a Sunday concert in the park; the **two mornings** are `tune_sandbar` and `tune_sandbar_tres`.

## Decisions (each with its reason)

- **D1 The four pieces are as their composers left them.** Not a note was changed. In the bank each stands beside its sister with the same bus, turn and fade, and those of the danger and of the patrol keep their place for the same 60 s. Each was looked at as a picture and measured in the bank (integrated, LUFS):

  | Piece | Length | In the bank | Its sister |
  | --- | --- | --- | --- |
  | `music_danger_mozambique` | 103 s | -25.5 | conga -22.4 |
  | `music_hunt` | 124 s | -27.5 | none; about 5 under the conga |
  | `music_patrol_retreta` | 100 s | -24.8 | march -23.3 |
  | `tune_sandbar_tres` | 103 s | -26.7 | the first morning -27.0 |

  The mozambique is 3 softer than the conga over its whole length. It has more air in it, and its drums strike as hard: its loudest twentieth of a second is at -21.2 beside -21.3. That is what `mix.py` holds a tier by, so -5 dB is as loud as it may be.
- **D2 One rule for the danger and for the patrol** (`TuneTurns`). The list asked for the change of tune at the seam only for the danger. The march lasts 35 s and a boat stays longer than that, so it gets the same. `danger_id` and `patrol_id` stay, and `danger_others` and `patrol_others` stand beside them: everything that names the first tune goes on naming it, and a third tune is a word in the data.
- **D3 The audio service says when a danger is another one.** A tune that still has its place there goes on from it, as `que-la-musica-respire` decided. Once the place is gone, the next tune comes. `TuneTurns` asks whether the place is still kept and has no clock of its own that could say something else.
- **D4 In a long danger the band changes at the seam.** What counts is how long a tune was heard. The change falls where the piece comes round: the last bar resolves on the first beat of the next round, under the crossing. The old one goes down as the new one comes up, in 1.5 s (2 s for the marches), so the two levels always add up to one. A test reads it ten times a second for five minutes. Under a boss nobody asks for the danger's tune (`el-ambiente` decided that), so a fight is to it what any calm is. It keeps its place for a minute and does not grow old meanwhile. After a longer fight it is the other's turn, from the first bar, and the hunt starts from its top. To hold a tune through a fight of three minutes it would have to be asked for under the boss, which three tests hold at 0. After three minutes of mambo nobody remembers where the conga was.
- **D5 This peer's own dice say which tune begins a run**, as the jukebox's do. They are a `RandomNumberGenerator` of their own, and a test holds that the game's numbers come out the same.
- **D6 `AudioManager` is as it was.** Scores of the same turn do not stop one another there. That is why they can cross, and why whoever asks must ask for one at a time. `DangerMusic` asks for one and sets all the others to 0 on every frame.
- **D7 A light on you is not a search.** The list had `ALERT_LOCK` among the states of people who look. The code says otherwise: a boat in that state has its light on a player who stands in plain view (`PatrolRoute.locked`). The hunt says "they look for you and do not have you", and there it would be a lie that costs something. So `ALERT_LOCK` stands with the chases (`sight_states`). The searches are `ALERT_SEARCH` of a boat, and `SEARCH`, `POINT_SEARCH` and `WALK` of a soldier.

  Its state does not always say so. A boat whose squad is ashore is `DOCKED`, whether its light follows somebody or goes round, and whom it follows is known to the host alone. It does not send the squad there either: the soldiers get a new point only when the light has lost the player. So somebody can walk about in the beam for as long as they like while the squad searches elsewhere. Each peer therefore looks for itself whether a boat's light is on its own player in plain view, by the light, the beam and the vigilance that every peer holds (`DangerMusic.in_light`; `LaunchSight` measures a launch at night in the same way). That counts whatever the boat is at. A light that only brushes the player brings ten seconds of conga, and that is no lie: in the light one has about two seconds before one is seen. The light is no danger by itself, for on its lap a boat has its march. A squad that searches far off is near to whoever stands in the light, so the conga does not ease there.
- **D8 Who is chased from far off is somebody else.** Who a soldier runs after is known to the host alone, but every peer has his place and his state. Nobody keeps a player in sight from 15 tiles (`ease_beyond_tiles`): a soldier sees 8 by day and 6 by night, 12 if one carries a torch, a chase at sea breaks at 10, and a boat's light reaches 14 on the island that is watched most. So a chase or a light farther off than that is after a friend, and is heard as the search it is for everybody else. A test reads these numbers from every patrol in the data. (A boat makes out a torch from 16 tiles. It has lost it again on its next step, and searches.) Nearer than 15 tiles the chase may be anybody's, and all who are near hear the conga: whoever has a soldier running past the bush has something to fear.
- **D9 A friend who is taken away is the conga for all**, however far. There is somebody to free, and that is the opposite of keeping still. A raid and any beast stay with the conga too.

  It lasts for as long as the friend can be freed. The soldier sits them in the dinghy and goes back to his search, and with somebody still free the squad stays: a minute from the capture at least, and three to five from its landing. That is the time to run to the dinghy. So it is read from the captive and not from the soldier, as the goal row reads it that sends the others there (`Objective.free_friend`): somebody who can be freed, alive, and whose player is still here. Whoever is held hears no hunt either, in the dinghy or aboard the boat, for nobody looks for them. A friend whom the boat hauled out of the water cannot be freed, so for the others it is the search again.
- **D10 At once one way, and after ten seconds the other.** Anything after somebody near brings the conga on that very frame. The hunt comes back after `hunt_after_s` with nobody running. The list said about six seconds, and it was built so. A run of the bot then had a crab that pinched twice, seven seconds apart, while soldiers searched: conga, one second of hunt, conga. So it is 10 s, the same wait that ends a danger (`calm_after_s`), and those two pinches are one stretch. When nothing is left to fear, what plays goes on through that wait: the band does not go on tiptoe just to stop. The hold times of `DangerState` are as they were.
- **D11 The hunt does not ease.** `que-la-musica-respire` plays a danger that is far for long at half. The hunt is already 5 LU under the conga, and it has bars with three instruments in them. At half they would be a hole that keeps every other tune quiet. The seconds of the hunt do not count towards that rule either: a conga that comes after a long search is whole. What is left to ease is a far raid and a far capture.
- **D12 What the music tells, and what it does not.** Somebody in a bush hears the hunt and knows that they are looked for and not seen. Here is what of that they could not know without it:
  - *That a search is on.* The conga said it already.
  - *That a chase began.* Within 15 tiles, and the whistle of whoever begins one is heard from 22 (`guard_whistle`). The squad's shout and the boat's loudspeaker are read by everybody.
  - *That a chase is over.* After 10 s. `lost_them` tells everybody after one and a half.
  - *That a friend is chased far off.* Not told: it sounds as the search did before it. The whistle and the friend can say it.
  - *Which of two is chased, when both are near.* Not told: both hear the conga.
  - *That a boat's light is on you.* It is drawn on the ground around you, and the eye opens over your head.
  - *That a friend sits in the dinghy.* The goal row says it and sends you there.
  - *That a soldier has come to comb this very bush.* Not told, and on purpose. `SEARCH`, `POINT_SEARCH` and `WALK` are one to the music, and how near he is does not change it. His steps tell, and the eye.

  So nothing is given away, and the hunt never says "you are safe": it says "not yet".
- **D13 The patrol's march follows the nearest boat**, as before, so two boats are one march, and it changes tune only at its seam.
- **D14 The first beach by turns, by the profile.** `Perfil` counts the runs of this install and keeps a log of them with their seeds. `run_number` reads which run this is, the number it has or will have in that log, and writes nothing. One counted run has one morning and the next the other. A run that was counted as it stood, when the host was lost or the game was closed, has its entry in the log and keeps that number. A new run with an old seed is a new run. Two friends may have different mornings, as they have different dice for all calm tunes.

  So the turn goes by the runs that are counted, and three things follow from that. Whoever gives up on the first island and starts over hears the same morning again, for a run hardly begun is not counted. So does whoever leaves a run for later and has a new one take its place. And a group's run that waits while its host plays another one alone moves up a number when that one is counted, so it may come back with the other morning. A turn with none of this would need one more thing kept in the profile, which run opened last and with what, written as each run begins and merged between two windows of the game. That is a lot of care for which of two tunes comes first, and the other one is among those that follow on the same beach. The parity of the seed would keep a run's morning whatever happens, but then two runs in a row would differ only by chance, and the point is that they do.
- **D15 The night takes turns too.** It also has two songs of its own and always opened with the same one. The turn is a rule for every place (`VitrolaTuning.by_turn`), so it came at no cost. In the first run of an install every place opens as it did.

## What is heard, in whole runs

Five whole runs of the bot with the change, and the same five without it, with every sound written down on the game's own seconds. They were played on 27 December, once the change was joined with main and with `que-la-musica-respire`: without it is commit 39839a7b1. (The runs of 23 December, before that, were shorter and easier, for main has changed the balance since.) Each pair of runs was the same to the second and to the last thing in the bag, and every danger and every march began and ended at the same second, for the music changes nothing. Three are played with care and alone, one with care and with four players, who are caught eleven times and lose, and one by a novice and a friend.

Whoever repeats them must let `EarClock.s()` give its frame back as it is. The bot turns `Engine.time_scale` up to play fast, and the ear's clock takes that for a party that sleeps.

Seconds that each piece was heard, and in brackets how many times it was begun or taken up again:

| Run | Conga | Mozambique | Hunt | March | Retreta | First morning | Second |
| --- | --- | --- | --- | --- | --- | --- | --- |
| seed 2, alone, 2111 s | 93 (5), now 12 (1) | 81 (4) | none | 235 (11), now 135 (8) | 100 (6) | 70 (1) | 88 (1) |
| seed 3, alone, 2733 s | 335 (15), now 126 (8) | 209 (10) | none | 304 (21), now 124 (10) | 180 (14) | 70 (1) | none |
| seed 11, alone, 1976 s | 128 (6), now 55 (3) | 25 (2) | 48 (1) | 123 (10), now 64 (5) | 59 (6) | 70 (1) | none |
| seed 5, four players, 6341 s | 2177 (23), now 475 (21) | 1002 (18) | 700 (9) | 1068 (35), now 354 (21) | 715 (26) | 22 (1) | none |
| seed 5, two novices, 2511 s | 469 (8), now 63 (4) | 148 (5) | 258 (3) | 333 (11), now 75 (6) | 258 (8) | 44 (1) | none |

The longest stretch with one tune and no change:

| Run | Danger, before | Danger, now | Patrol, before | Patrol, now |
| --- | --- | --- | --- | --- |
| seed 2, alone | 44 s | 44 s | 46 s | 46 s |
| seed 3, alone | 100 s | 82 s | 39 s | 25 s |
| seed 11, alone | 48 s | 48 s (the hunt) | 39 s | 21 s |
| seed 5, four players | 369 s | 310 s (the hunt) | 369 s | 100 s |
| seed 5, two novices | 192 s | 192 s (the hunt) | 51 s | 51 s |

- **Nobody hears a round of the conga twice running, nor one of the march.** The longest danger of these runs, over six minutes, had the conga seven times round. Now the conga and the mozambique take turns in it, with half a minute of the hunt. The longest patrol, as long, had the march ten times round. The retreta may play longer than the march did, for it is a piece of 100 s and still in its first round.
- **The hunt has nobody to take turns with.** A search of five minutes had it two and a half times round.
- **The hunt and the conga change places** eleven times in the run of the four, five of them within a minute at worst, and three times in that of the novices. Without the captives of D9 and the light of D7 it was twenty times with the four. The third run with a hunt has it alone.
- **A friend who is held is the conga.** With the four the guards held somebody for nearly ten minutes of danger. For five and a half of those nothing else was after anybody near, and the hunt would have told the others to keep still.
- **A light that goes round is the conga too.** In the same run a docked boat's light went over the player four times in fourteen seconds, for under two seconds each time, while its squad searched elsewhere.
- **The mornings do not show here.** Each run had an install of its own, so each was a first run and opened with the first one. The turns are read by the tests, with the real shell and three runs in a row.
- The list measured 892 s of conga on end. Those logs were written with an ear that ran six times slower than the run (`que-la-musica-respire` found it), so a danger's quiet wait of 10 s lasted a minute there. The bot's tool also held the audio service still, so no score ever lost its place. `sound_log.gd` lets it run now.

## Left out

- **The night, the reef and the rest with new tunes.** Nobody asked, and the four pieces are what there is.
- **A third state of the music for the light on you.** It is the conga: one is seen.
- **A softer conga while a friend is chased near by.** Whom he runs after is not known to a guest, and it would need a new synced property.
- **A docked boat as a danger of its own.** It is no threat of the tuning today, and its squad is. By day it has no light. It may call out to somebody in the water then, but it neither chases them nor tells its squad until it has lost them, so to them it is a search.
- **A conga for whoever stands beside a friend in the light.** The light is on the friend, who hears it. A soldier who runs at them is the conga for both (D8).
- **A morning that turns with every run begun** (D14).

## Reference games

- **Shattered Pixel Dungeon** (`Music.playTracks(tracks, chances, shuffle)` and `playNextTrack()`; `SewerLevel.SEWER_TRACK_LIST` with `SEWER_TRACK_CHANCES`): a level has a list of tracks, and as one is over the next of the queue follows. Borrowed: a list for one thing, and the change where a piece ends. (`playTracks()` again: a list that is asked for while it plays goes on): borrowed, it is our minute. Rejected: the chances. Each track of the list (1, 2, 2, 1, 3, 3 in the sewers) is put in the queue or left out by its chance, so the same one may come twice running. Here it is strictly the other's turn. (`SewerLevel.playLevelMusic()`: the one `SEWERS_TENSE` for as long as the ghost's quest is on): rejected, it is what we had. (`Mob.notice()` with `showAlert()`, and `showLost()` where `Mob.Hunting` goes back to `WANDERING`): borrowed, being hunted and being looked for are two things and each has its sign. There the sign is over the monster's head, for whoever sees it.
- **Brogue CE** (`updateMonsterState()` in `Monsters.c`: from `MONSTER_TRACKING_SCENT` to `MONSTER_WANDERING` towards `lastSeenPlayerAt`; the sidebar of `IO.c` writes "(Hunting)" or "(Wandering)" under each monster in view): borrowed, the same two words, and that the player may know which. Rejected: that every monster has its own. The music has one for all of them, the worst.
- **Dungeon Crawl Stone Soup** (`monster_info` in `mon-info.cc`: `BEH_WANDER` is shown as `MB_WANDERING`, and `foe_memory` in `mon-behv.cc` keeps a monster after its foe for a while after it was lost): borrowed, going back takes longer than starting. It has no music.
- **Don't Starve Together** (wiki "Soundtrack", as `la-banda` read it; `docs/REFERENCE_DST.md` has no entry on music): the same danger tune for a whole season, which its players complain of. `la-banda` wrote then that ours could take a list later. This is the list.

## Solo

One offline player has all of it: two tunes for the danger, the hunt, two marches, two mornings. With nobody else on the island a chase is always theirs, so the rule of the far friend never speaks: no guard keeps them in sight from that far. There is nobody to free either: whoever is caught alone hears the conga to the end, and never the hunt. Every rule but that of the friend in the dinghy has a test with exactly one offline player on the real sandbar with its real boat.

## Risks

- **Nobody has listened to it.** The pieces were judged by their notes, their numbers and their pictures. The first to play it with the sound on should hear a hunt from beginning to end.
- **The two jumps of the hunt.** Twice the whole band jumps out of the bushes, 4 dB up with a cymbal, and it was a goat. Whoever hides could take it for "they saw me". It comes at the same place each time and the band laughs at it at once. If it frightens more than it should, the cure is `db` of its sections J and J2, and to render it again.
- **A marimbula in two chairs.** `tune_sandbar_tres` has the marimbula twice in its band ("marimbula" and "soft", 10.5 dB apart), because the synthesiser's marimbula is up to 25 dB louder on some notes than on others. If `band.py` is ever evened out, join the two and render the piece again. `tune_sucu`, `tune_mangrove` and `song_guaguanco` have the same instrument.
- **Two small sounds over the mozambique.** `a-tono` gave the bell of the dusk and the two calls of the sea notes that the march and the conga share. The mozambique is in B minor: the bell's G and D are in it, but the C and the F of the two calls (`sea_open`, `sea_shut`) rub for a moment. They come when a squad goes ashore and leaves the sea open, and when it is watched again, and only half of the dangers have that tune. The second march and the hunt have all four notes.
- **A tune that comes back begins a second or two in.** At its seam a piece goes out over its own first bar, and waits there. The conga is over in 51 s and the march in 35, so after them the sister still has that place and goes on from it, under its fade. The other way round a minute has gone by, and it starts from the top.
- **A first bar as the boat leaves.** Nobody knows how long a boat or a danger stays, so now and then the other tune comes in at the seam and has only a second or two to play. It was so twice in the 199 entries of the danger's tunes, the hunt and the marches in these runs, both times a march.
- **One hunt.** Whoever is looked for five minutes on end hears it more than twice. It is soft and long, and a second one would be the next piece to write.
- **A run of the bot is no player.** It hides less than people do, so it hears the hunt less.
