# Design: a-su-tiempo

*A su tiempo*: in its own time, neither before nor after.

## Decisions (each with its reason)

- **D1 The picture leads, the sound follows it.** The host counts a hit on the tick of the press, and the drawing shows it 0.105 s later, when the stroke lands (`SwingArc.until_blow`). The eye forgives a sound that comes a little late and not one that comes early. So the hurt and the death ask the same question the flash and the puff ask, and wait as long. A blow with no swing about (a trap, a fire), or one that a client hears of late, is heard at once.
- **D2 The whoosh starts 0.05 s before the arm crosses**, for it swells to its loudest in about that time.
- **D3 Three ways through the air, not one for each weapon.** A fist, a spear and a throw move in a way of their own, and what they hit already has a sound by its body. A sound for each of the weapons would say the same thing twice.
- **D4 A bite is a sound of its own, on the creature's data.** It is heard as the jaws are seen to shut (`CreatureLook.snapped`), also on the air: a near miss is worth hearing. The crocodile, the sharks and the moray say it with their state already, at the same instant, and stay as they are. A test walks every creature: whatever is drawn biting is heard biting.
- **D5 A dive splashes only in water.** The splash leaves the pelican's own cry and hangs from the drawing, which knows where it came down.
- **D6 The cast keeps its one sound.** Its plop now falls when the float does (0.6 s), and only the nibbles and the line coming back are new. A plop by signal and one inside the cast would be heard as a stutter.
- **D7 The bench joins the other work.** It is a row of the same table, with a phrase (tap, tap, file, file) as a build has. Since it is heard now, the work radio answers to it: somebody at the bench of a camp is working.
- **D8 The gusts follow the drawing, and the dice stay for whoever does not see it.** With the flashes turned down the gust is not drawn, and a storm at its start has none yet. After a drawn gust the dice wait 15 s, twice what the next takes. No two are heard within 3 s, for the sky runs faster while everybody sleeps.
- **D9 A struck sound strikes at once, and a test measures it.** The recipes of 41 sounds that answer to something seen (`STRUCK` in `tools/audio/test_sfx.py`) must reach half of their loudest within 60 ms. Six failed and were cut or drawn together at the front: the crocodile's clap (0.2 s), the box found by digging (0.28 s), the machete in a branch (0.1 s), the net over an animal (0.2 s), and the patrol plane's box, whose thump came 0.58 s after it was seen on the sand. A bird's feet now come before its folding wings, for what the drawing tells is the touch.
- **D10 What a hit starts waits for the blow.** A punched scorpion comes out from under its stone on the tick of the hit; its click was heard at the press and took the place of the hurt. Its next state's sound now waits with the hurt. With two players on one animal the blow still to come is the one asked for, whoever's body is first in the tree.
- **D11 The drawings tell the moment, not the end.** Three of their signals came late or never: `CrossingWeed.let_go` when the loose tufts had faded, 2.4 s after the hull was free (`loosened` tells the moment, and only while the hull floats), `BirdFlight.landed` never at 60 frames a second, for the height is rounded and was already 0 a frame before (the clock tells it now, on a perch too), and the crabs' `dug_in` when they were gone (`digs` tells the start). A gull that comes back beside a raft lands on nothing and says nothing.
- **D12 Only some are heard to brake.** Three whole runs by the bot counted `skid` up to 78 times a minute: the crabs of a night raid run and stop at every step. It is the animal's own field now, as its bite is.
- **D13 The wreck has its gulp, and the break ends with the planks.** `raft_break` had the sea's gulp as its last part, 1.4 s in, on top of `wreck_under`, which the drawing tells when the hull goes under: at 0.8 s for boards and 2.4 s for a boat. It is cut there.

## Reference games

- **Shattered Pixel Dungeon** (`CharSprite.attack` with its callback: the hit is dealt and heard when the picture of the swing ends; `Mob.defenseProc` and `Sample.playDelayed`, 0.125 s for an arrow or a dart): borrowed, the hit is heard with the picture. Rejected: that the rule waits for the picture. In real time, with four players, the hit counts at the press and only what is seen and heard waits.
- **Brogue CE** (`flashMonster` in `Combat.c`: whoever is hit flashes at the moment the message says it): borrowed, one instant for everything that tells a hit.
- **Dungeon Crawl Stone Soup** (`sound.cc` `check_sound_patterns`: a sound hangs from each message by its text): borrowed, the sound hangs from what the player is told. Rejected: from the text. Here it hangs from the drawing.
- **Don't Starve Together** (wiki "Sea Fishing Rod", `docs/REFERENCE_DST.md` "Warn before you hurt"): borrowed, a nibble one hears before the bite, and the growl, the snap and the cry as three things.

## Solo

Everything here is heard by one offline player in their own run. Nothing needs a teammate. A teammate's swing, line and bench are heard the same way from where they stand.

## Risks

- **More sounds in a fight.** The whoosh, the hurt, the bite and the fall are four short sounds in half a second at most. Swings and falls stay a tier under hurts and bites.
- **An animal off the screen draws less.** What its drawing does not do is not heard, as it is not seen.
