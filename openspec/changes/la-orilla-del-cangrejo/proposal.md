## Why

Four promises of what went in today did not hold to the end (read against the game on 2026-12-27):

- `con-otra-melodia` says that a dead player who walks as a crab hears the beach it walks on, tunes and beds. The tunes, the danger, the march, the sea, the wind and the motors did. The surf, the growth, the lagoon, each ground's own bed, the fires, the nightfall, the hurricane, the camp's radio and a Músico's song still went by the friend their player had watched. If that friend had sailed, the beach was mute, or played the song of a raft far out.
- The same change says that a shark comes, the conga plays, the shark goes, and three seconds later the tune goes on. One that is shooed ended the conga at once. One that was killed did not: the conga played on until the second at which it would have struck, near ten seconds with nothing in the water.
- `la-obra-perdida` gives back most of the thirst, hunger and energy that an island began with, and "Guardar y salir" says so with the words "casi como al llegar". Somebody who landed tired and has slept since reads that their night is lost, and it is not. Somebody who leaves the same island a third time does not get what they landed with.
- `bicho-que-se-ve-venir` says that a bite's drawing goes toward the one it bites until its mouth is on them. A raid crab turns for home in the step after its last bite. A friend's screen often learns of the bite and of the turn at once, looked for the bitten player behind the crab, found nobody and drew the shortest reach.

## What Changes

- Whoever walks as a crab hears all of the island's sounds from the crab's tile, and nothing of a friend's crossing.
- A killed shark ends the danger as a shooed one does, and so does the tiger that turns as the small shark that stood for her is killed.
- A bite is drawn toward the one its warning pointed at, also when the animal has turned away by then.
- The question behind "Guardar y salir", alone, and the player's guide say "casi como cuando empezaste en ella, y lo dormido no se pierde".

Sound, drawing and words only. No balance number changes and nothing new is sent between peers. With exactly one player, offline, all but the first are heard, seen and read; there is nobody to be a crab beside.

## Capabilities

### New Capabilities

### Modified Capabilities
- `audio`: "A crab has the music of the beach", "Place beds stop off the island and never change the simulation", "A real threat starts the danger stem".
- `ui-shell`: new, "The question before leaving a run for later says what stays".

## Impact

- `game/scripts/audio/`: `ear_spot.gd` (`cell`), `monte_ambience.gd`, `island_sounds.gd`, `work_radio.gd`, `sabor_music.gd`, `world_sounds.gd`, `danger_music.gd`; `game/scripts/sabor/sabor.gd` (`reaches`).
- `game/scenes/ui/pause_menu.gd`, `tools/text/en_menus.json`, `game/locale/en.po`, `docs/release/guide.es.md` and `guide.en.md`. The plan `lo-que-toca-hoy` quotes the question and has the new words.
- `game/scripts/art/creature_motion.gd` (`_turned_to`).
- `test_la_orilla_del_cangrejo_solo.gd`; `test_bicho_que_se_ve_venir_solo.gd` for the bite; `test_la_obra_perdida_solo.gd` for the words.
