# Design: que-no-canse

*Que no canse*: so that it does not tire. It is what a Cuban asks of a song that will be played all night.

## What was measured

Sharpness is Zwicker's (DIN 45692), in acum: how much of a sound's weight lies in the high bands of hearing. The game as a whole goes from 1.6 to 2.0 from one second to the next. The share over 4 kHz is what the test looks at (D9). Each number is the sharpest take of the sound.

| Sound | Sharpness, before and now | Share over 4 kHz, before and now |
|---|---|---|
| `step_brush` | 2.38, 1.84 | 0.52, 0.15 |
| `work_leaf` | 2.45, 1.93 | 0.50, 0.16 |
| `page_turn` | 2.84, 1.91 | 0.73, 0.21 |
| `bench_rasp` | 2.14, 2.02 | 0.37, 0.28 |
| `step_wet` | 2.15, 1.89 | 0.36, 0.25 |
| `pickup` | 2.12, 1.62 | 0.11, 0.02 |
| `pickup` at the top of its scale | 2.7, 2.25 | 0.30, 0.13 |

## Decisions (each with its reason)

- **D1 The same gesture, darker.** Each recipe keeps its length, its number of takes and what it tells: a foot that comes down and stems that close behind it, two pulls at a leaf and the stalk that snaps, paper that lifts and lies down. What went away is the hiss over 4 kHz, which said nothing. What was left had to be told with less, so the brush has a body (a low pat) and two crackles that can be told apart, the leaf a snap one can hear, and the page a pat where it lands.
- **D2 A step in the brush is as loud as one on sand.** The levels of a walk, a run and a crouch are the same for every ground, so the difference was in the file and its bank level. The mix check measures plain energy, and to an ear the same energy is louder the brighter it is. Measured as heard, over a run, the step was 3 dB over the one on sand, and it is even with it now. The unit test weighs both files as an ear does (K-weighted, ITU-R BS.1770, the loudest 50 ms of the loudest take): by that measure it was 4 dB over and is 0.3 dB under, so half a dB more in the bank fails the test. It loses no meaning: a step on land carries to no patrol, whatever the ground (`StepNoise`).
- **D3 Two more, by the same rule.** With the test written, five sounds were over its limit and not three. The file at the bench and the step on the reef flat are a tick and a step like the others, for whoever works or walks there, so they were darkened too, by a little. The limit was not raised to let them through.
- **D4 The blip loses its edge.** The list only asked for the scale. But a square wave carries its harmonics up with it: at the octave the old blip had 2.7 acum, more than the leaf that this change softens, and that is where the scale stays when a locker is emptied. It is the same two notes through a low-pass at 1.5 kHz. The bot's four runs show the other reason: of its 333 pick-ups only 5 came within 1.6 s of the one before, for a bot takes its time. The scale is for whoever empties a locker, and the softer blip for every other time. It sits on its tier's target, since it still has to be heard.
- **D5 A pentatonic scale, five steps, and there it stays.** On those five notes no two clash, so any number of things sounds well. It ends on the octave. Higher it would whistle. The raft's locker holds six stacks, so to empty it is the whole scale, once. Each step is 1 dB softer, since a higher blip cuts through more.
- **D6 A new tuning for each run, and none within it.** The blip was played at a pitch up to 4% off, a new one each time, so that no two were alike. In a scale that is an instrument out of tune. The 4% is drawn once for each run of things, by the listener's own dice, and what is picked up now and then is still never quite the same.
- **D7 A step is what is heard.** Several things at once are one blip and one step. A stack is one step, however many are in it. Two blips closer than the bank lets the sound repeat are one, and the second takes no step. What a friend throws is a clap of hands and not a blip, so it takes none and breaks no run. Taking out is silent, as it was. What is crafted goes into the bag with the same blip, as it did, and climbs with the rest.
- **D8 The pause is the player's.** 1.6 s of the clock of the ear (`EarClock`), so a night that runs fast under those who sleep does not cut the run of whoever is emptying the locker.
- **D9 The test measures plainly.** The tools' tests have only Python's own library, so CI looks at the share of a take's energy over 4 kHz, with the filter the small speaker's check already had. It follows the sharpness of a noise well enough: 0.3 is about 2.1 acum. It is asked of a list (steps, strokes, the ticks of a work, the raft's ropes, the pick-up at the top of its scale, a use, the page, the menus' ticks: whatever the bot's runs had more than once in two minutes, and its like) and of every sound with four takes or more, for that is what they were given takes for. The takes are read out of the bank and not guessed from file names, so the twelve instruments people talk with, whose files are vowels, are asked too: the brightest, the comb, has 0.13. The sharpest today is a swimming stroke, 0.29. Only what climbs a scale is measured over its file's own pitch, at the top of the scale. The bank's small spread is not counted, for it goes down as often as up, and over a run it is the file that is heard. At the very top of theirs the three sharpest (`swim_stroke`, `work_sand`, `bench_rasp`) have 0.31. `mix.py --check` is for whoever changes a sound; CI runs the same rule in `test_mix.py`, with a test that the check fails and names the take. An alarm may be as sharp as it likes. That is its work.
- **D10 The report is a list of where to look.** `run_mix.py` weighs each sound's times a minute, how loud it was and how sharp, and puts the first at 100. Over the list it says what it is not: nobody's ear was asked, and it does not know what a sound is for. `test_run_mix.py` holds the sharpness to the norm's own marks and the list to its order. It needs numpy and scipy, as the tool does, and is skipped without them. CI installs neither, so whoever changes the tool runs it. At the top are and will be the steps on sand and on rock. They are heard most, they are dark (1.4 and 1.5) and they sit in the softest tier. After them comes the instrument of whoever the player talks with, which is dark too.
- **D11 The numbers are in the sound bank.** `RunSounds` reads it already for the thunder and the thirst. The bank's own check says when a scale does not start at 0 or does not go up.
- **D12 A stack out of the locker is one sound.** The key that takes a row clicked as well (`ui_press`), always the same and as loud as the first blip: by the top of the scale it was 6 dB over the note. Now a row whose stack fits in the bag is heard as the pick-up alone, as a thing taken off the sand is. The window knows before the host answers (`RaftLocker.gives`, asked of this peer's own copies), so a guest hears no click either, and the blip when the stack arrives. The click stays where nothing else answers the key: an empty row, a full bag, and a stack put in. Leaving it to `spoken_for` would not do, for the menus may be looked at before the bag in a frame, and a guest's blip comes frames later.

## What it changes in a whole run

The same run of the bot (36 minutes, seed 2), mixed as the game does, with the files of before and of now: the step in the brush weighs 26 where it weighed 43 (the step on sand is 100), and harvesting 16 where it weighed 22. The step in the brush was 4 dB louder than now, and as many of them get lost under the sea as of the steps on sand, one in five.

With the change in, seeds 2 and 5 ended as they had, to the second and to the last thing in the bag: nothing that is heard changed what was played. The scale was heard up to its top in both, far more often than anybody will hear it, because in a bot's log one second of the listener is six of the bot's. That is why D4 counts by the bot's own seconds, and why the pick-up's place in the report of such a log says little.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.move()`: one file for each kind of ground, each step at a pitch up to 5% off, more in water; `Item.doPickUp()`: one sound, the same for anything and any number; `Gold.doPickUp()`: the gold's own, up to 10% off): borrowed, what repeats is never quite the same. Rejected: that the tenth thing in a row sounds as the first. There a pick-up costs a turn, and here a locker is emptied in three seconds.
- **Brogue CE** (`message()` and `formatCountedMessage()` in `IO.c`: a line that comes again is not written again, its count goes up, and from a hundred on it says "many"): borrowed, a run of the same thing is told as a run, with a top where it stays.
- **Dungeon Crawl Stone Soup** (`message_line::merge()` in `message.cc`, with the option `msg_condense_repeats`: the same, as "x2"): the same idea. Rejected: an option for it.
- **Don't Starve Together** (wiki "Turf": each turf has a walking sound of its own): borrowed long ago (`los-pasos`), and kept: the brush is still the brush.

## Solo

All of it is heard by one offline player with their own bag, feet and hands. A friend's bag is not heard, as before, so it takes no step of one's own scale, and each player climbs with what they pick up themselves. A friend's step in the brush is the same softer file.

## Risks

- **Softer can be too soft.** A step in the brush is lost under the rest one time in five, as one on sand is. If players miss it, the level goes up and the hiss stays out.
- **A plain measure can be fooled.** A sound with little over 4 kHz can still be unpleasant, as a square wave at 2 kHz is. That is what the report's sharpness is for, and in the end an ear.
