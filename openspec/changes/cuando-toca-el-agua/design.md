# Design: cuando-toca-el-agua

*Cuando toca el agua*: when it touches the water. That is when it sounds, and not before.

## Decisions (each with its reason)

### Falls

- **D1 The splash waits for the picture, and not for a number.** `BodyWater.plunged` comes from each peer's own drawing of a body, in the frame in which the figure goes through the water. A fall takes 0.24 to 0.38 s, by how it goes (`WaterTuning.step_off_s`, `cliff_s`, `fall_s`), so a fixed wait would be wrong most of the time. A small helper, `PlungeWatch`, is told who goes in and says when each arrived. `SeaSounds` and `WorldSounds` share it.
- **D2 A fall that is not drawn is heard after 0.6 s** (`splash_late_s`). A figure that was moved more than 96 px shows no fall, and a body may have no figure yet. 0.6 s is longer than the longest fall (0.38 s) and short enough to belong to it. Whoever is out again before they reached the water made no splash.
- **D3 Three falls keep the sound they had.** When the raft comes apart, that crash is everybody's splash, and it also takes the place of a fall that was still in the air. A swell that sweeps this peer's own player off crashes at once (`swell_crash`), and the player's big splash comes as they land. The two no longer fall together: at the same instant the splash stands 12.7 dB out of the crash and the sea in its best band, and 0.3 s later 21.9 dB. One swell does both to a raft at its last: then the crash that breaks her is the splash of whoever it swept as well, and no big one follows. El Chapuzón, where a whole crew jumps in, has `swim_party`.
- **D4 Ashore only a cliff splashes.** `HandSounds` hears `plunged` too, off a crossing, and plays `fall_in` when it is hard. A guest is told of a fall by the host as well (`PlayerBody.fell`), before or after they see it, so that word only sets the 0.6 s, and it is dropped when the splash was heard already. Nothing splashes over a fall that puts them down or kills them: that is said by its own sound, and it is no joke. Whoever goes over with crouch held is under water to the rules from the first instant. The drawing took them down with no fall, so a dive was heard at once and a splash 0.6 s later over nobody. Now `BodyWater` draws the fall, as the art spec asks ("one who goes in with the dive held still goes over the edge first"), and the one splash says both: no dive is heard while a body is in the air on its way to a splash. Off a rock nothing splashes, so there the dive is heard.
- **D5 The hurt of a cliff comes first.** The health goes at the step off the edge and is heard then, 0.3 s before the splash. Those are two moments and both stay. Moving the hurt would be moving the rules.

### Things

- **D6 What flies is heard when it lands, where it lands.** `AdriftPoint.FLY_S` (0.36 s) is the drawn flight, on the crossing's clock, and the plop is placed at the thing and no longer at the thrower. What had no room in a bag flies the same way, so it waits the same time and not `plop_after_s`. Two that land together from one player are one plop.
- **D7 What a rider held as they fell in plops after them**, 0.6 s after the fall (`plop_after_s`, 0.45 before). With the splash now at up to 0.38 s, 0.45 left 0.07 s between the two. Over the splash and the sea by night, `drop_plop` stands out 28.5 dB with 0.07 s and 33.7 dB with 0.22 s. `problems()` keeps the plop from coming before the latest splash.

### Sharks

- **D8 The animal of a pass is quiet, and the pass speaks.** On a crossing the rules keep a real shark for the pass, whose look is hidden while `CrossingSharks` draws another in its place. `CreatureSounds` told its windup and its strike, and `SeaSigns` told the fin and the lunge. `CrossingSharks.stands_in` says which animals those are, and `CreatureSounds` leaves out their warning, state and jaws. It still tells that they are hurt and that they die, for a rider does that to the real one.
- **D9 The rush is heard as it is drawn.** At sea `SeaSigns` reads the pass (`Part.RUSHING`), and by the clock only where none is drawn. So a shark that was killed, or that finds nobody and no hull to bite, is no longer heard to lunge at nothing. For the killed one the reading alone was not enough: the shark of a pass dies uncounted (`CoopSession.UNCOUNTED_KILL`), under no name of an animal, so `FallenLook` laid nothing, the pass never heard that it was over, and a dead shark was drawn to rush and to bite. `draw_kill` now takes the kind from the animal itself. Its body lies on the water and its pass ends, as the art spec has it ("Killed before it strikes"). Ashore the sound leaves the states of the four sharks and follows `HunterSwim.lunged`. The tiger was left out of that at first: the drawing had her swim on, and the rules bring nothing once the small shark that stands for her is dead ("A warned shark that dies brings no pass"), so she rushed and bit at nothing. Now she turns and goes, as one that was sent off, and `shark_off` says so. After her strike there is nothing to call off, and she goes the way she goes.
- **D10 Jaws.** `jaws_snap` is the bite of the four sharks, as the drawing shuts them. It comes 0.2 s after the rush, and there it stands 29.0 dB out of the rest of `shark_lunge` and of the sea. At sea it is only for whoever is in the water: a bite on the hull has the hull's blow. Ashore a strike of which no jaws are seen within `bite_late_s` (0.25 s) is heard all the same, because the bite is news of the player's health. The bite that ends a run is heard at once and not as it is drawn: alone at sea nobody has a last stand, the death takes the HUD with it, and `SeaSigns` too, one picture before the jaws are seen to shut. `AlarmSounds` tells the bells of a death at once for the same reason. It holds for whatever has jaws at sea, by the cause of the death, and one who was down before they died had their bite already.

### Dominoes and the flare

- **D11 `DominoTable.slapped` says when.** Each peer's table runs on its own clock, so each hears its own picture. The voice at random gaps stays for a table that is not drawn. Washing the tiles stays silent, for they are pushed about and nobody slaps one.
- **D12 The flare's recipe is retimed and its listener is not.** The cap at 0, the fizz of the flight from 0.05 to 0.35 s with a note that falls, the thump at 0.35 s (`FlareLook.FLIGHT_S`), and then the fizz where it lies, to 1.48 s. The thump is louder than it was and has a body at 190 Hz. Over the sea and the night's music it stands 26.1 dB clear in the bands from 180 to 900 Hz at 0.35 s. With a thump as the old one (volume 1.0, with no body under it) the falling note stood out 31.3 dB there and the landing 19.8 dB, and the landing is the news. A test measures the shipped file: its thump starts within 0.05 s of the drawn landing.

### Wading

- **D13 The picture says who walks.** `WaterPassage.wading()` is true for a body drawn on its feet, which is within 28 px of dry ground. There `PatrolCues` plays `step_wet` once a walker's stride (0.9 tiles), one foot and then the other. Deeper it is `swim_stroke` as before. A body with no figure swims, as before. A friend is heard by the same rule in `CompanySounds`.
- **D14 The noise is what it was.** What patrols and creatures hear comes from the movement (`StepNoise`), which does not know of the picture. The ripple at the feet reaches as far as ever and now opens with each step. Where nobody is there to hear it the step is a walker's. Where it carries to a patrol it is as loud as the stroke would be, with either foot, for the ear of somebody near a patrol must not be told less than before. The same level over both is not the same sound: in the bank a wet step is 4.1 dB softer than a stroke (-25.4 and -21.3 dB, the loudest 0.05 s of each with its bank level), and `wading_lift_db` gives that back. A test measures the two shipped files.
- **D14b Whoever stands still in the shallows makes no step.** They float to the rules, and near a patrol they give themselves away all the same, so the ripple goes on every 1.6 s. A stroke there could pass for treading water. A wet step, one foot and then the other, was heard from somebody whose feet are planted. The eye has the ripple, and the ear has nothing, for nothing moves.
- **D15 In the air nobody swims.** While the body is still falling the rules have it in the water, and a stroke could fall before the splash. There is none until it is in, for this peer's own player and for a friend.
- **D16 Found on the way: a stride is forgotten after a stop and not after a frame.** The simulation moves a body 60 times a second. A screen that draws more often sees it stand still in between, and there `PatrolCues` threw the part of the stride away. At 75 pictures a second and more the player heard none of their own steps and strokes, and saw no ripple. The test over localhost showed it, for a program without a window draws as fast as it can. Now the stride is forgotten after `stopped_s` (0.1 s).

### The tide

- **D17 It is told as the edge starts to move.** The water is drawn over the sand for `TideCreep.TURN_S` (6 s) before the turn, and `TideKeeper.coming_flood` foresees it on every peer from the clock alone. That is the moment at which somebody can still pick up what lies there. The turn itself then says nothing. If nobody could foresee it (whoever joined in the last six seconds, an island whose tide only fills pools and a chamber, a clock that was set on), the turn speaks as before.
- **D18 The greatest speaks for all.** `coming_flood` now also says whether it is the king tide that comes. Then `tide_surge` is heard and no `tide_flood`. On the final bar each step is told by `tide_surge`, the last one louder, as before but six seconds sooner.
- **D19 Under the king tide the day's own tide is silent**, and in the frame in which the great one comes or goes. The sea covers more than it would, and its small turn is not seen. When the king tide goes out while the day's comes in, only the ebb is heard, for that is what the eye sees.
- **D20 What catches somebody is still at the turn.** `tide_caught` is the water closing in the cave, not a warning. The hurricane's surge is not foreseen by anybody and keeps its moment.
- **D21 The great tide has a tone.** `tide_surge` and `tide_flood` were both a wash, and one was only heavier. A triangle that climbs from 196 to 392 Hz in one second now runs inside it. In those bands (180 to 420 Hz) the sound stood 24.4 dB out of `sea_laps` and the wind, and now stands 38.3 dB; in a gale 21.2 and 34.9; by night with the sea and the music 20.1 and 32.8. Louder tones (0.9 and 1.2 in place of 0.6) gained about 2 dB there and took 2 to 4 dB from the wash, which is what makes it water.

## The two recipes, old and new

Rendered, and measured with the compressor of the game and the bands of hearing, over `sea_laps` at its full level and `wind` at 0.6 (a crossing) and at 1.0 (a gale), 24 places of the loops each, and over a night's crossing with the sea and the music. "Out of the sea" is the best band of the sound over the same band of everything else, in dB. Both were looked at as spectrograms over the laps and the wind.

| | small speaker | attack | laps and wind | gale | night with music |
|---|---|---|---|---|---|
| `flare_throw` old, thump at 1.22 s, bands 180 to 900 Hz | 0.0 dB | 0 ms | 28.7 | 26.6 | 16.4 |
| `flare_throw` new, thump at 0.35 s, the same bands | -2.4 dB | 0 ms | 37.9 | 35.4 | 26.1 |
| `tide_surge` old, bands 180 to 420 Hz | -4.4 dB | slow on purpose | 24.4 | 21.2 | 20.1 |
| `tide_surge` new, the same bands | -3.6 dB | slow on purpose | 38.3 | 34.9 | 32.8 |

In the picture the old flare has a note that rises and falls for a whole second with a second blow at its end. In the new one the note falls into the thump and a broken fizz follows. The old tide is one cloud. In the new one a bright line climbs through it. After `mix.py --apply` both keep the level in the bank they had (-6.0 and -5.0 dB).

## Where the code said otherwise

- The item has a pier splash hard ashore. It is not drawn so: `BodyWater` is hard on an island only when the last dry ground was a cliff's. Off a rock, a dock or the sand the figure steps in, and that stays silent.
- The item keeps the sound of a gift with no room at `plop_after_s`. Its picture flies as a thrown thing's does, so it is heard with that.
- The item has the king tide and the day's flood fall in one frame. They do when the king tide comes in (at 270 s of the day), and it also covers the day's next high turn as it goes out (630 s). Both are in D19.
- `SeaSigns` told a lunge by the clock even for a shark that was already dead, and the pass itself was drawn on after its shark was killed (D9).
- `FloodWatch` breaks a soft wave of its own as each step over the final bar arrives. It is the step itself, six seconds after the warning, and stays. What `WorldSounds` tells of the tide now follows the same rule as `FloodWatch`: nobody who had left the island in the frame before hears it.

## Left out

- **A splash for whoever steps in off a rock or the sand.** It is drawn as a step, and it would be heard at every landing.
- **A sound for the washing of the tiles.** The item asks for silence, and the table is rarely watched that long.
- **`BodyWater.waded` as the clock of the steps.** It comes with each drawn foot, at the pace of the pictures. No step on land is heard that way, and the stride keeps both alike.
- **The surfacing** (`surfaced`, `dived`): a dive and its end are heard already (`dive_under`, `come_up`).

## Reference games

- **Shattered Pixel Dungeon**. `ItemSprite.update()`: a thing that drops is heard as its fall ends (`dropInterval`), by the ground it lands on, and in water with a ripple in the same frame. Borrowed: the end of the drawn flight is the moment, and water has its own sound. `Hero.move()`: a step in water has the water's sound and any other the ground's, one for each step. Borrowed: wading is a step. We keep a stroke besides, for our water has a depth. `CharSprite.onComplete()` and `Mob.onAttackComplete()`: a blow counts, and is heard, when its animation is over. Borrowed as the rule for the ear only: our rules strike on the host's tick and each peer's picture says when that is heard. `PiranhaSprite.onComplete()`: its bite leaves a ripple and has no sound of its own. Rejected. `Chasm.heroFall()` plays its sound as the hero goes over the edge, and `Chasm.heroLand()` only shakes the screen. Rejected: we have the water in sight, and it is the end that splashes.
- **Brogue CE**. `playerFalls()` in `Time.c`: one line as the player goes, and after the new level is there another that says where they landed, "deep water" too. Borrowed: the landing is its own news. `Globals.c`, the feature `DF_FLOOD`, whose second part `DF_FLOOD_2` holds the line that says the area is flooded: it comes as the trap springs and the water starts, for `spawnDungeonFeature()` spawns the second in the same call, and the draining (`DF_FLOOD_DRAIN`) has none. Borrowed for the tide: the start is told, once.
- **Dungeon Crawl Stone Soup**. `dgn-shoals.cc`: `shoals_apply_tides()` raises and lowers the Shoals' tide with no word at all, and only `shoals_release_tide()` has a line in the sound channel, when the one who called the tide lets it go. Rejected: there the tide moves a little every few turns and never rests, and ours comes twice a day and takes what lies on the sand. Borrowed: the great tide has a word of its own.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Falling overboard" and "Waves and rogue waves", with the wiki pages they name): nobody swims there, and whoever falls in is put ashore. Our notes say nothing of how it sounds. Nothing borrowed.

## Solo

One offline player hears all of it: their own fall, their own sweep, what they throw, one shark, the bite that ends their run, the tiles of their own table (a companion holds the other hand), the flare, their own feet in the shallows and the tide. Friends only add: each is heard softer, by the same moments.

## Risks

- **A drawing that never tells.** Each sound that waits for one comes by itself after a time in seconds (0.6 s for a fall, 0.25 s for a bite), and the shark's rush by the crossing's clock.
- **A slow computer.** Below about ten pictures a second a fall may be over in two of them. The splash still comes in the frame of the picture.
- **A guest whose line stutters** may see a friend put in the water far away. That is the fall which is not drawn, and it is heard late, once.
- **The first second of a flood on a very small beach** is easy to miss for the eye. The ear now has it six seconds earlier, from the nearest ground it will cover.
