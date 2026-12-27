# Design: la-mar-con-lo-suyo

*La mar, con lo suyo*: the sea, with what is its own. What is heard out there is the sea's, and the island's stays on the island.

## Decisions (each with its reason)

- **D1 Nobody hears the patrol of the island they left.** `PatrolSwell.level` asks for no distance while a boat is in its horizon warning, because the boat is not drawn yet and has no place. On a crossing the player stands 256 tiles from the island, and the warning swelled there as well. In the logs of two whole runs of before, it goes from 0.06 to 0.99 between seconds 12 and 32 of the first crossing, and then to nothing. No boat came. It is the same motor that later means the cutter, so its first lesson was a false one. `RunSounds._hears_the_island` now asks whether the player this peer hears with left by a route or waits on the next shore, as `PatrolCues` and `GuardWord` ask for their own. A dead player who walks as a crab is the exception, there and in `PatrolCues`: the crab is always ashore beside somebody who stayed, and its player cannot choose another friend to watch meanwhile, so the one they watched may be long gone (`EarSpot.as_crab`).
- **D2 The boats are still read.** Their calls are counted and dropped. If they were not looked at, the first look after the landing, or as somebody lands back, would find three calls at once. An all-clear is heard half a second after its call since `que-la-musica-respire`, so one that waits is dropped too (`GuardWord.drop_calm`), or it would be heard on the next beach.
- **D3 Whoever the squad took hears its boat.** `CoopSession.off_island` counts them as away too, but they sit in that very boat, and "A friend rowed off is no all-clear" says that they hear it go. So `taken` is left out of the rule, unless they had left by a route: then it was the cutter that took them. Alone it changes nothing, for the scene of the capture has the calls already. With a friend at sea to watch, their ears are that friend's, and the motor stays with the island (D1): `taken` lasts until the party next lands, and every horizon warning until then would swell over the friend's crossing. But the one word that they are gone is about them, so it gets through (`GuardWord.goes_with_me`).
- **D4 Sticks on the course are told.** `lo-que-trae-la-mar` decided the contrary (its D3): sticks take little and come often, and if everything in the water had a warning, none would be one. Two things have changed. The row has called them since `piedra-al-frente`, so a player with their eyes on a rope was told by nothing. And `CrossingCourse.hits` says which of them will strike, so the ear can be told of those alone. How often that is was counted over 60 plans for each island and distance, as the host rolls them, with nobody at the paddle: 0.9 a crossing in the first two islands, 3 to 4.4 in the last ones, 8 at the very most in two minutes. Sticks that pass by say nothing. A whole run of six crossings has between nine and fifteen, and each leaves five seconds to do something about it.
- **D5 Once for each lot, and never late.** The knock comes as the sticks come onto the sea (`hazard_lead_s`, 5 s), or when the vessel is steered into their way. Under `sticks_least_s` (0.8 s) it is left out, because the blow is about to say it. A first look only marks what is there. It is for whoever has a deck under them: a swimmer's row asks for another thing, to get out of a lane, and gives its side in words.
- **D6 The lookout's whistle and the knock are two moments.** Whoever stands at the bow calls sticks two seconds before they are on the sea, with `silbido`. The knock comes when they are there, as a rock's surf does after the same whistle.
- **D7 Its own sound, and not `hit_palos`.** That one's caption says that sticks are on the hull, and it would be false. `palos_cerca` is two hollow logs, 465 Hz and then a fourth higher, with the partial of a bar on each and the water that laps over them. The item asked for one that goes down (520 Hz, then 390). Going up it is a question and not something that has landed, and it lies further from every other sound of the bank (0.62 on the readers' scale, against 0.59, where 0 is the same sound). It has one take, for it is a signal.
- **D8 In a squall the rock starts at 0.65.** What says that it is a squall is the sky and not the crossing's blow: the wind and the rain last longer than the fifteen seconds that hit. The numbers are below. Out of a squall it stays at 0.3, for there it was heard well enough.
- **D9 The wave climbs and the leak bubbles.** Same ids, same moments, same captions, same level in the bank. `swell_call` gains a triangle that climbs from 240 to 760 Hz as the hiss grows. `leak_run` has less than a third of its noise, and its bubbles are half as high again.
- **D10 A tool test holds the tone.** It renders the tones and the noise of each recipe apart and compares them over 200 Hz. The wave was 6.9 dB under its own noise and is 4.0 dB over it. The leak was 2.1 dB over and is 13.8. The knock is 8.6 dB over. The test asks for 3. Another asks that the wave's tone climb an octave or more, for one that stood still or fell would be as far over the noise and would not say that something rises. The rock and the waterspout are water too and stay as noise: the tones of `rompe_cerca` are 24 dB under its noise, those of `tromba` 4. They are not one call but loops that grow for five seconds and for twenty, so what sets them apart from the sea is that they grow, from one side. The rock was only too soft at first, in a squall (D8). The waterspout is out from under the sea five seconds after it is called (8.7 dB by day and 5.1 in a squall, by the measure below), with fifteen to go.
- **D11 A rope's pitch is how tight it is.** From 0.92 slack to 1.12 fast, on `CrossingRopes.pulled`, which every peer has for every rope. Alone a rope takes eight seconds and six or seven pulls, each about half a semitone higher. The last pull comes a moment before the knot, at about 1.115, and the knot (`rope_tight`) is the top.
- **D12 A rope keeps to one take, and the bank's own spread goes.** `rope_haul` was heard up to 6 % higher or lower by chance, twice what a pull climbs, and its three takes are not tuned alike (the second and the third are 2.4 and 2.1 % higher). Either would have hidden the climb. So the spread is 1 %, and each rope has its take. `SeaSoundTuning.problems()` holds the one against the other: the least that a rope climbs from a pull to the next is 3 %, and the spread may take 2 of them. Nothing is lost: what the takes were for is that no two pulls be the same, and now none is.
- **D13 One's own rope is in front.** With hands on two ropes the listener's own is heard as it is, and the other one `haul_other_db` (3 dB) softer besides `mate_db`. The item took the first in the list, which may be a friend's. With none of one's own it is the first. Each rope counts its own repeats: two that are taken up at once go on pulling at once, and the bank's 0.1 s would have hidden one of them all the way.
- **D14 The launch and the skiff have the motor they are drawn with.** `tools/art/vessels.py` draws a truck's motor open to the air on the launch, and an outboard on the skiff's stern. So the launch goes with the old car's `almendron_motor` and the skiff with the family boat's `lancha_motor`, both with the cord and the coughs of `motor_catch`, at the level those routes have. The last part of the job may have been an oar and not a drum of fuel. The picture shows the motor all the same, and the sound follows the picture. No guard hears it: that is the car's price, written on its route.

## What was measured

Nobody listened to these: where they were made there are no ears, only the pictures and the numbers. Each sound was laid over the bed of a crossing at the levels of the game, with the ducking of the ambience that the game does. By day the bed is the sea and the wind at 0.6. By night it has `sea_laps` too. In a squall it is the sea, the wind at 1 and the rain. The numbers say how far the clearest band of hearing stands over all the rest, in dB, without the sea's tune unless a row says so. Under 3 nobody hears a thing.

| | where it speaks | day | night | squall |
|---|---|---|---|---|
| `swell_call` before | 250 to 800 Hz, middle of the sound | 9.5 | 8.9 | 7.4 |
| `swell_call` now | the same | 25.4 | 24.5 | 23.8 |
| `leak_run` before, one leak | 400 to 1900 Hz, half of the time | 3.5 | 3.5 | 1.3 |
| `leak_run` now | the same | 7.8 | 7.5 | 6.0 |
| `palos_cerca` | 250 to 800 Hz, at its best | 31 | 33 | 32 |
| `rompe_cerca` at 0.3 | all bands, half of the time, with the sea's tune | 6.1 | 6.0 | -2.2 |
| `rompe_cerca` at 0.65 | the same | 15.9 | 15.8 | 7.6 |

- **The wave** was loud enough before, but in the hiss, where the sea is too. Its strongest line stood 10 dB over what is round it, as far as the sea's own lines do with no wave at all (10 dB). Now it stands 27 dB over, and it is clear from 0.14 s after the call and not from 0.4 s. A small speaker also gives more of it: it loses 3 dB there and not 6.
- **The leak** says in a squall what it said by day. On the readers' scale of how far two loops lie from each other it was 0.52 from `sea`, its nearest, and 0.38 as a phone plays both. Now it is 1.08 and 0.96, and the nearest are a river and a colony of birds, which no crossing has.
- **The rock** at 0.65 in a squall is as clear as at 0.3 on any other sea.
- In the pictures the old wave is a cloud that thickens, over a cloud. The new one has a bright line that climbs through it, with the third partial above. The old leak's bubbles lie under 1300 Hz in the grain of the sea; the new ones go up to 2200 and stand out one by one. The knock is two bars with the sea dark between them.
- **Other recipes were tried for the wave**: louder and earlier (0.55 and 0.7, 4 to 7 dB more), from 180 to 560 Hz and from 220 to 880, with no vibrato, and with a tremolo. Louder it came near the cutter's siren (0.72 and 0.61 on the readers' scale, against 0.80 and 0.67), the one sound that it must not be taken for. The item's own numbers were the best of them.

## A crossing now

Two whole runs of the computer's player, alone, on the seeds of the logs of before (3 and 11): six crossings each, all of them on the raft, and both reach Florida. They were made twice. The first pair is from the tree this change was written on. There every crossing begins and ends on the same tenth of a second as in the logs of before, so the two can be laid side by side. The second pair is from the tree with the newest main and the other sound changes in it. The bot and the numbers of the game have changed there, so its runs are others.

| crossing | motor of the island's boats, before | now | the cutter's, first pair | sticks told, first pair | second pair |
|---|---|---|---|---|---|
| 1 | up to 0.99, from 12.2 to 32.2 s and from 11.5 to 31.5 s | none | | 1 and 0 | 1 and 0 |
| 2 | 0.8 s at the start, and from 47 to 61 s behind the cutter (seed 3) | none | 28.6 to 47.2 s, and 19.6 to 41.6 s | 0 and 0 | 0 and 0 |
| 3 | none | none | | 1 and 3 | 4 and 3 |
| 4 | none | none | | 4 and 2 | 4 and 2 |
| 5 | none | none | | 2 and 2 | 2 and 2 |
| 6 | none | none | 117.9 to 139.9 s, and 115.9 to 137.9 s | 3 and 3 | 3 and 3 |

- **The motor** means the cutter and nothing else. The two all-clears that a boat of the coast cay called out over the second crossing (seed 11) are gone too. In the last fifth of a second of the first crossing the loop is there again, at 0.06: that is the boat of the next island, and they are landing.
- **The sticks** are told ten to fourteen times in a run, never two within seven seconds, and the bot paddles clear of nearly all: one lot strikes in each run of the second pair, five seconds after it was told.
- **The rock** starts at about 0.3 on a common sea, and at 0.66 the three times that one came in a squall. One that the raft was steered into late began at 0.46.
- **The ropes**: 63 were made fast in the second pair, with 410 pulls, six or seven each. All begin at about 0.92 and end between 1.09 and 1.12. The first pair says nothing of them: in the recorder the game runs six times as fast as a listener's own clock, and the pulls came six times too seldom. The second was made in a copy where that clock is the game's.
- **The big wave** came eight times in the twelve crossings of the second pair, and a leak ran twice, for three seconds.
- **The launch and the skiff** were not taken in any of the four runs. Only the tests have heard their motors.

## Where the code said otherwise

- The items gave `palos_cerca` two takes. A sound that warns has one, unless it speaks ("Sounds heard all the time have takes").
- They asked for the same question that `PatrolCues` asks, `off_island`. That would have hushed the boat for whoever sits in it: see D3.
- "The pitch ends at 1.12". Nothing is pulled any more at 1.12, for there the rope is fast: see D11.

## Left out

- **The sea's tune after a shark, and the march for the cutter.** Two items of the same reading are about the music. They go in a change of their own, with the music that is being written now.
- **A knock for a swimmer**: see D5.
- **A warning for sargassum.** It has its line, it takes hold softly, and it is not a blow.

## Reference games

- **Shattered Pixel Dungeon** (`items/weapon/melee/Flail.java`, `duelistAbility()`): each spin of the flail plays the same chains at `0.9f + 0.1f*spin.spins`, so three spins climb, and one hears how wound up it is. Borrowed for the ropes, by how tight each is and not by how often it was pulled. Also (`actors/mobs/DelayedRockFall.java`, `fx()` and `act()`): the cells where rocks will come down shed earth until they do, and the sound comes with the fall. Rejected for the sea: there the eye has the whole room, and here it is on a rope or on a leak.
- **Dungeon Crawl Stone Soup** (`dat/dlua/lm_tmsg.lua`, `TimedMessaging`): a portal that will close is heard as a line, "You hear the brisk tolling of a distant bell". One word says how much time is left, from `stately` to `frantic`, and another how far it is. Borrowed: one sound that says how much is left. And its messages wait for `_have_entered_level`, so that none is given with the player's place on the level before. That is D1's fault, seen and avoided there.
- **Brogue CE** (`RogueMain.c`, `startLevel()`): a level that is left stops, with `awaySince` written down. As the player comes back, `updateEnvironment()` runs for at most 100 turns of what was missed, before the level is shown. Borrowed: what went on where nobody was is no news (D2). Also (`Combat.c`, `attack()`): a fight out of sight is one line a turn, "you hear combat in the distance", whatever the number of blows. Not borrowed: what is off our screen is heard one by one, from its side.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, on [Hound/DST](https://dontstarve.wiki.gg/wiki/Hound/DST)): growls that get louder announce a wave of hounds, for the player it comes for. It is where our patrol's swell comes from. Borrowed again: a warning is for whoever the danger can reach. Those notes say nothing of what is heard of a boat's rope or of driftwood.

## Solo

One offline player gets all of it. On every crossing they hear no patrol that is not there. The sticks are for them most of all, because nobody looks ahead while they pull a rope. They haul the ropes one by one and hear each climb. Nothing here waits for a second player, and a friend adds only a softer rope or a boat that the one ashore still hears.

## Risks

- **Nobody has listened to the three sounds.** The numbers say that they stand out and not that they please. If the climbing tone of the wave is too much like a whistle, its `volume` of 0.4 in `sounds.json` is the one number to bring down, and the tool test says how far it may go.
- **A late crossing with nobody at the paddle** has up to eight knocks in two minutes, and as many blows.
- **A guest on a bad line** steps the boat's course a moment late, and may be told of sticks that the host has just cleared. The row has the same moment.
- **`mas-letra-chiquita`**, written and not built, said that driftwood makes no noise. Its spec and its D11 are brought up to date here, so that it does not undo this one.
