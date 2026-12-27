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
- **D4 In a long danger the band changes at the seam.** What counts is how long a tune was heard. While it stands under a boss it does not grow old. The change falls where the piece comes round: the last bar resolves on the first beat of the next round, under the crossing. The old one goes down as the new one comes up, in 1.5 s (2 s for the marches), so the two levels always add up to one. A test reads it ten times a second for five minutes.
- **D5 This peer's own dice say which tune begins a run**, as the jukebox's do. They are a `RandomNumberGenerator` of their own, and a test holds that the game's numbers come out the same.
- **D6 `AudioManager` is as it was.** Scores of the same turn do not stop one another there. That is why they can cross, and why whoever asks must ask for one at a time. `DangerMusic` asks for one and sets all the others to 0 on every frame.
- **D7 A light on you is not a search.** The list had `ALERT_LOCK` among the states of people who look. The code says otherwise: a boat in that state has its light on a player who stands in plain view (`PatrolRoute.locked`). The hunt says "they look for you and do not have you", and there it would be a lie that costs something. So `ALERT_LOCK` stands with the chases (`sight_states`). The searches are `ALERT_SEARCH` of a boat, and `SEARCH`, `POINT_SEARCH` and `WALK` of a soldier.
- **D8 Who is chased from far off is somebody else.** Who a soldier runs after is known to the host alone, but every peer has his place and his state. Nobody keeps a player in sight from 15 tiles (`ease_beyond_tiles`): a soldier sees 8 by day and 6 by night, 12 if one carries a torch, a chase at sea breaks at 10, and a boat's light reaches 14 on the island that is watched most. So a chase or a light farther off than that is after a friend, and is heard as the search it is for everybody else. A test reads these numbers from every patrol in the data. (A boat makes out a torch from 16 tiles. It has lost it again on its next step, and searches.) Nearer than 15 tiles the chase may be anybody's, and all who are near hear the conga: whoever has a soldier running past the bush has something to fear.
- **D9 A friend who is taken away is the conga for all**, however far. There is somebody to free, and that is the opposite of keeping still. A raid and any beast stay with the conga too.
- **D10 At once one way, and after ten seconds the other.** Anything after somebody near brings the conga on that very frame. The hunt comes back after `hunt_after_s` with nobody running. The list said about six seconds, and it was built so. A run of the bot then had a crab that pinched twice, seven seconds apart, while soldiers searched: conga, one second of hunt, conga. So it is 10 s, the same wait that ends a danger (`calm_after_s`), and those two pinches are one stretch. When nothing is left to fear, what plays goes on through that wait: the band does not go on tiptoe just to stop. The hold times of `DangerState` are as they were.
- **D11 The hunt does not ease.** `que-la-musica-respire` plays a danger that is far for long at half. The hunt is already 5 LU under the conga, and it has bars with three instruments in them. At half they would be a hole that keeps every other tune quiet. The seconds of the hunt do not count towards that rule either: a conga that comes after a long search is whole. What is left to ease is a far raid and a far capture.
- **D12 What the music tells, and what it does not.** Somebody in a bush hears the hunt and knows that they are looked for and not seen. Here is what of that they could not know without it:
  - *That a search is on.* The conga said it already.
  - *That a chase began.* Within 15 tiles, and the whistle of whoever begins one is heard from 22 (`guard_whistle`). The squad's shout and the boat's loudspeaker are read by everybody.
  - *That a chase is over.* After 10 s. `lost_them` tells everybody after one and a half.
  - *That a friend is chased far off.* Not told: it sounds as the search did before it. The whistle and the friend can say it.
  - *Which of two is chased, when both are near.* Not told: both hear the conga.
  - *That a soldier has come to comb this very bush.* Not told, and on purpose. `SEARCH`, `POINT_SEARCH` and `WALK` are one to the music, and how near he is does not change it. His steps tell, and the eye.

  So nothing is given away, and the hunt never says "you are safe": it says "not yet".
- **D13 The patrol's march follows the nearest boat**, as before, so two boats are one march, and it changes tune only at its seam.
- **D14 The first beach by turns, by the profile.** `Perfil` counts the runs of this install and keeps a log of them with their seeds. `run_number` reads which run this is and writes nothing. It is strict: one morning, then the other. A run left for later has not been counted and has the same number as before. One that was counted as it stood, when the host was lost or the game was closed, has its entry in the log and keeps that number. A new run with an old seed is a new run. Two friends may have different mornings, as they have different dice for all calm tunes.
- **D15 The night takes turns too.** It also has two songs of its own and always opened with the same one. The turn is a rule for every place (`VitrolaTuning.by_turn`), so it came at no cost. In the first run of an install every place opens as it did.

## What is heard, in whole runs

Five whole runs of the bot after the change, and the same five before it, with every sound written down on the game's own seconds. Each pair of runs was the same to the second and to the last thing in the bag, for the music changes nothing. Three are played with care and alone, one with care and with four players, and one by a novice and a friend, who are seen more often.

Seconds that each piece was heard, and in brackets how many times it was begun or taken up again:

| Run | Conga | Mozambique | Hunt | March | Retreta | First morning | Second |
| --- | --- | --- | --- | --- | --- | --- | --- |
| seed 2, alone, 1763 s | 81 (7), now 33 (3) | 47 (4) | none | 266 (13), now 131 (8) | 135 (8) | 70 (1) | none |
| seed 3, alone, 2744 s | 281 (9), now 151 (6) | 130 (5) | none | 379 (19), now 171 (10) | 209 (14) | 70 (1) | none |
| seed 11, alone, 1975 s | 139 (7), now 25 (2) | 65 (4) | 48 (1) | 125 (9), now 55 (5) | 69 (4) | 70 (1) | none |
| seed 5, four players, 2718 s | 149 (10), now 75 (6) | 64 (3) | 10 (1) | 478 (19), now 169 (12) | 310 (13) | none | none |
| seed 5, two novices, 2323 s | 383 (7), now 126 (4) | 145 (5) | 112 (4) | 254 (8), now 72 (4) | 183 (7) | 46 (1) | none |

The longest stretch with one tune and no change:

| Run | Danger, before | Danger, now | Patrol, before | Patrol, now |
| --- | --- | --- | --- | --- |
| seed 2, alone | 12 s | 12 s | 51 s | 46 s |
| seed 3, alone | 100 s | 51 s | 54 s | 39 s |
| seed 11, alone | 48 s | 48 s (the hunt) | 42 s | 42 s |
| seed 5, four players | 41 s | 41 s | 62 s | 62 s |
| seed 5, two novices | 190 s | 52 s | 51 s | 51 s |

- **Nobody hears a round of the conga twice running.** The longest danger of these runs, three minutes and ten seconds, had the conga nearly four times round. Now it is the hunt for 47 s, the conga, and the mozambique. The retreta may play longer than the march did, for it is a piece of 100 s and still in its first round.
- **The hunt and the conga change places** four times in all, all in the run of the novices, and three times within a minute at worst. With the six seconds of the list it was six times, and five within a minute (D10). The other two runs with a hunt have it alone.
- **The hunt is heard by whoever is looked for.** The careful bot hides well: one search in seed 11 and one of ten seconds in seed 5. The novices had squads after them for four minutes, on and off, and a raid in the middle of it.
- **The mornings do not show here.** Each run had an install of its own, so each was a first run and opened with the first one. The turns are read by the tests, with the real shell and three runs in a row.
- The list measured 892 s of conga on end. Those logs were written with an ear that ran six times slower than the run (`que-la-musica-respire` found it), so a danger's quiet wait of 10 s lasted a minute there. The bot's tool also held the audio service still, so no score ever lost its place. `sound_log.gd` lets it run now.

## Left out

- **The night, the reef and the rest with new tunes.** Nobody asked, and the four pieces are what there is.
- **A third state of the music for the light on you.** It is the conga: one is seen.
- **A softer conga while a friend is chased near by.** Whom he runs after is not known to a guest, and it would need a new synced property.
- **A hunt for a boat that has its squad ashore** (`DOCKED`). It is no threat of the tuning today, and its squad is. While the soldiers search, its light can rest on somebody for a moment and the hunt goes on. They get the point from it and come, and with them the conga.

## Reference games

- **Shattered Pixel Dungeon** (`Music.playTracks(tracks, chances, shuffle)` and `playNextTrack()`; `SewerLevel.SEWER_TRACK_LIST` with `SEWER_TRACK_CHANCES`): a level has a list of tracks, and as one is over the next of the queue follows. Borrowed: a list for one thing, and the change where a piece ends. (`playTracks()` again: a list that is asked for while it plays goes on): borrowed, it is our minute. Rejected: the chances. By chance one tune comes three times running. (`SewerLevel.playLevelMusic()`: the one `SEWERS_TENSE` for as long as the ghost's quest is on): rejected, it is what we had. (`Mob.notice()` with `showAlert()`, and `showLost()` where `Mob.Hunting` goes back to `WANDERING`): borrowed, being hunted and being looked for are two things and each has its sign. There the sign is over the monster's head, for whoever sees it.
- **Brogue CE** (`updateMonsterState()` in `Monsters.c`: from `MONSTER_TRACKING_SCENT` to `MONSTER_WANDERING` towards `lastSeenPlayerAt`; the sidebar of `IO.c` writes "(Hunting)" or "(Wandering)" under each monster in view): borrowed, the same two words, and that the player may know which. Rejected: that every monster has its own. The music has one for all of them, the worst.
- **Dungeon Crawl Stone Soup** (`monster_info` in `mon-info.cc`: `BEH_WANDER` is shown as `MB_WANDERING`, and `foe_memory` in `mon-behv.cc` keeps a monster after its foe for a while after it was lost): borrowed, going back takes longer than starting. It has no music.
- **Don't Starve Together** (wiki "Soundtrack", as `la-banda` read it; `docs/REFERENCE_DST.md` has no entry on music): the same danger tune for a whole season, which its players complain of. `la-banda` wrote then that ours could take a list later. This is the list.

## Solo

One offline player has all of it: two tunes for the danger, the hunt, two marches, two mornings. With nobody else on the island a chase is always theirs, so the rule of the far friend never speaks: no guard keeps them in sight from that far. Every rule has a test with exactly one offline player on the real sandbar with its real boat.

## Risks

- **Nobody has listened to it.** The pieces were judged by their notes, their numbers and their pictures. The first to play it with the sound on should hear a hunt from beginning to end.
- **The two jumps of the hunt.** Twice the whole band jumps out of the bushes, 4 dB up with a cymbal, and it was a goat. Whoever hides could take it for "they saw me". It comes at the same place each time and the band laughs at it at once. If it frightens more than it should, the cure is `db` of its sections J and J2, and to render it again.
- **A marimbula in two chairs.** `tune_sandbar_tres` has the marimbula twice in its band ("marimbula" and "soft", 10.5 dB apart), because the synthesiser's marimbula is up to 25 dB louder on some notes than on others. If `band.py` is ever evened out, join the two and render the piece again. `tune_sucu`, `tune_mangrove` and `song_guaguanco` have the same instrument.
- **Three small sounds over the mozambique.** `a-tono` gave the bell of the dusk and the two calls of the sea notes that the march and the conga share. The mozambique is in B minor, where the C and the F of those sounds rub for a moment. They come at dusk and when a squad lands or leaves, and only half of the dangers have that tune.
- **A tune that comes back begins a second or two in.** At its seam a piece goes out over its own first bar, and waits there. The conga is over in 51 s and the march in 35, so after them the sister still has that place and goes on from it, under its fade. The other way round a minute has gone by, and it starts from the top.
- **A first bar as the boat leaves.** Nobody knows how long a boat or a danger stays, so now and then the other tune comes in at the seam and has only a second or two to play. It was so three times in the 89 entries of these runs, always a march.
- **A run of the bot is no player.** It hides less than people do, so it hears the hunt less.
