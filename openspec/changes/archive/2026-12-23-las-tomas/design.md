# Design: las-tomas

A *toma* is a take: the band plays it again, and it is never quite the same.

## Decisions (each with its reason)

- **D1 Takes from the recipe, not by hand.** `sfx.py` renders take *n* by moving the recipe's own numbers a little (pitch 7 %, tone 14 %, times 14 %, levels 18 %), with dice seeded by the sound's id and the take's number. So a take is the same on every machine, and a changed recipe changes all its takes.
- **D2 As loud as the first.** Each take's loudest twentieth of a second is matched to the first's, so the mix (`mix.json`) that was set for one file holds for all, and no step sticks out.
- **D3 Never the one just heard.** Four takes at random repeat one in four, which is what the ear catches. Leaving out the last one costs one number a sound.
- **D4 Signals have one take.** The thirst warning or the loudhailer must be known by its first tenth of a second. Takes are for what the player does all day, not for what the game says.
- **D5 Files, not a voice made in the game.** Godot's `AudioStreamRandomizer` would do the picking, but the bank then holds a stream that the mix check, the credits check and the tests cannot read as a file, and its dice are the engine's own. A list in the bank entry is six lines of code.
- **D6 The dice are the sound's.** They are `AudioManager`'s own, as for the pitch, so the simulation never sees them.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java`: `Sample.INSTANCE.play(Assets.Sounds.STEP, 1, Random.Float(0.96f, 1.05f))`, `HIT` at 0.8 to 1.25; `Assets.java` with a step for grass, water and stone): one file and a random pitch, which this game had already borrowed. Not enough here: a turn-based hero takes a few steps a minute, ours one a second.
- **Brogue CE** and **Dungeon Crawl Stone Soup** (`reference/`): no steps.
- **Don't Starve Together** (wiki "Turf": each turf has a walking sound of its own): borrowed long ago by `los-pasos`; its steps vary too, which is the idea taken here.

## Risks

- **Nobody has listened yet.** The takes are measured: same length, same loudness, a clean end, and different from each other. The first take of every sound is the file the owner already knows.
