# Design: con-el-corazon-en-la-boca

*Con el corazón en la boca*: with one's heart in one's mouth, as after a fright.

## Decisions (each with its reason)

- **D1 The heart beats for the last 25 seconds, not for all of a low Salud.** The first idea was a beat at every second breath of the edge from 40 down and at every breath from 25 down, whenever something drains. Counted out, that is ten beats for thirst, but about forty for a hurricane (half a point a second), and over a hundred, three minutes of them, for an empty stomach (a fifth of a point). A sound that plays for minutes is an alarm clock, and one learns not to hear it. So `HeartBeat` asks how fast the drains take Salud, over the last three seconds (`MeterTrend`, the HUD's own arrow), and the heart beats only if nothing would be left in `heart_left_s` (25 s). It then says one thing: at this pace nothing is left in a moment. What a blow takes is no pace, for two crab pinches are not a drain.
- **D2 How many beats.** Measured through `MetersHud` itself, from a body in good health down to nothing:

  | What takes it | A second | Beats | Of them soft, as it passes 25 |
  |---|---|---|---|
  | Drowning | 10 | 1 | 0 |
  | Thirst | 2 | 9 | 0 |
  | Manchineel | 0.8 | 16 | 3 |
  | The hurricane, out in it | 0.5 | 18 | 3 |
  | Hunger | 0.2 | 18 | 3 |
  | A wound, from 24 | 0.1 | 0 | 0 |
  | A wound, from 10 to its floor of 1 | 0.1 | 10 | 0 |

  So under 20 is the most that one fall can give, and all but the three soft ones come within its last 25 seconds. A night gives none by itself: nothing in the dark takes Salud.

  Whole runs of the bot, written down and counted: a careful player alone who lands in Florida after 1802 seconds, two whole nights among them, heard none. A beginner alone who dies of thirst on the fifth island after 1402 seconds heard 8, all in the last 17 seconds. The first player of four, in a run of 4078 seconds, who falls twice and is got up with little Salud, an open wound and bad food in them, heard 22, in three goes of 3, 9 and 10. (The sound log runs the world at six times its pace, and `EarClock` counts the listener's seconds, so its files show too few of all that is timed by ear. These were made with one second for one.)
- **D3 Three soft beats, and silence.** Whoever is hurt and safe has the edge for as long as they stay hurt, which may be the rest of an island. The heart says once that it is there: three beats, soft, from three seconds after Salud came down to 25. `health_low` speaks first, at once or after another warning's 1.4 s. They come again only after Salud was over 30.
- **D4 It keeps off whatever else the body says.** The HUD hears what `AudioManager` plays, and for 1.3 s after one of the body's own alarms, a blow or a cue of the HUD, no beat comes. That is shorter than a breath (1.6 s), so one beat is left out and the next is on time. While the heart is heard, `hurt_drain` does not come as a cue of its own: it is the same sound, and it would be a beat out of step.
- **D5 The breath is the listener's.** The red edge breathed in the world's time, so at night, with everybody asleep and the world at several times its pace, it panted. It and the heart now count on one `EarClock`. By day nothing changes. "Reducir destellos" holds the edge steady for the eyes and does not touch the heart, which reads the breath itself and not what is drawn.
- **D6 Whose heart.** The one whose meters are on the screen: this peer's own player, or the teammate a dead player watches. How that body is when first shown is no news. Whoever is down has `last_stand` already, a heart of its own, so this one is silent.
- **D7 A choice sounds like what the text says happened.** At the raft that never sailed the sail comes out "and down came the rest": `take_apart`, boards that come loose. Not `raft_break`, which means that one's own raft is lost. The suitcase opens (`chest_open`) and the capsule has something in it (`find_box`). The letters name nothing: they give Ánimo to all who are near, and `morale_up` tells it. What the choices lay on the ground is quiet, so each is one sound.
- **D8 The carrier's route says what being freed means.** `net_cut` answered every carrier whose `freed` turned true, and six routes have one. Only the turtle is in a net. `storm_tie` is `rope_tight`, `care_is_repair` is `care_done`, as each step of a repair is already. No list of routes in code: a new boat says it with its data.
- **D9 A boat is lost when it is gone and was never tied.** The item said: when `gone` turns true on a route with `storm_tie`. The code says that this is not enough: the same field turns true as the riders sail off in it after the storm, and they would hear their own boat washed away. A boat that sails was tied before, so `freed` tells the two apart. The camp's pieces go with the same `washed_off` at the same moment, and the bank plays an id once in a tenth of a second, so the boat waits 0.4 s: it is the bigger loss and must not be swallowed by a rain catcher's.
- **D10 What a joiner is told is not news.** A carrier stands on a joiner's island a moment before the host's word of it comes, so for them the boat went from loose to gone while they looked. It is silent for its first two seconds there (`care_settle_s`), as the other listeners do with everything they first see. The listener also keeps each carrier by itself and not by its route's name, so the boat of one island is not compared with that of the last.
- **D11 A roof turns the rain down and adds nothing.** Rain at 0.45 of its level and wind at 0.55, where `StormOverlay` draws the rain thinner: under a roof, in a house, in the rooms of a ship. The hurricane's shelter is another question: a pit counts for that and is open to the sky. A new loop of drops on the leaves was thought of. The rain that sinks says it already, and one more loop would be heard for minutes. The loops' own fades (3 s and 2.5 s) carry the change, so whoever runs in and out of a door does not hear the storm flap. It holds for the trade wind and the norte too, for a house is a house. Thunder is whole: nobody is told less of what may strike.
- **D12 At sea there is no roof.** The raft's awning keeps the sun off, but the rider is in the weather, and the ground under a crossing is still the last island's.
- **D13 The no at sea is data.** #597 gave the sea a line of its own (note 30) in place of "it is not the time", which was in the list of the notes that say no, and the new one was not. One number.
- **D14 The way up has the sound of the way up.** `morale_up`, once, as Ánimo climbs into a better tier by itself. The tiers already keep five points between coming and going, so one does not sit on the line. The minute between two (`animo_up_gap_s`) is for whoever walks in and out of the firelight. A jump counts for that minute as well: lighting a fire cheers at once, and the climb it starts is the same good news.

## Left out

- **A beat for all of a low Salud with a drain on** (the item's own rule): see D1.
- **The heart's own sound.** `hurt_drain` is a soft low heartbeat, half a second long, and has been heard to be one on small speakers since en-cualquier-bocina.
- **A caption for the heart.** The red edge is the same news for the eyes, beat for beat.
- **Rain on the roof**: see D11.
- **The hurricane's howl under a roof.** The rain and the wind of a hurricane sink there as a squall's do. The howl stays whole: it is the danger itself, and whoever waits it out in a house or a pit listens for the moment it lets go.
- **A boat washed off for a skipper's or a guard's boat.** They leave with their own people in them, and are heard to.

## Reference games

- **Brogue CE** (`IO.c` `printMonsterInfo()`): the sidebar calls poison "Fatal Poison" when what it still has to take is at least the health that is left, and "Poisoned" when it is not. Borrowed whole for D1: a drain that ends you is told apart from a drain that hurts you. It says so from the first turn; ours waits for the last 25 seconds, because a sound cannot stand in a corner of the screen as a word does.
- **Dungeon Crawl Stone Soup** (`ouch.cc` `ouch()` and `player.cc` `flush_hp()`, `poison_is_lethal()`): the low hitpoint warning comes with every loss of health under `hp_warning` per cent, but a loss to poison gives it only if the poison is lethal. Borrowed: the same difference. Rejected: a warning at every loss. Also (`shout.cc` `_noise_attenuation_millis()`: a wall takes twelve times as much of a noise as open floor does, a closed door eight): borrowed for D11, what stands between the ear and a noise takes a part of it.
- **Shattered Pixel Dungeon** (`Hero.java` `damage()`): `HEALTH_WARN` or, for a harder one, `HEALTH_CRITICAL` over a blow that took a good share of what was left, louder the worse it was. Borrowed: louder the less is left. Rejected: by the blow. A blow is heard here already, and it is what comes after it that nobody hears. Also (`Hero.java` `actOpenChest()` and `onOperateComplete()`): a tomb, a chest and a skeleton each have a sound of their own as they are opened. Borrowed for D7.
- **Don't Starve Together** (wiki "Overheating" and "Freezing", `docs/REFERENCE_DST.md` "Temperature: overheating and freezing"): the edge of the screen and a sound together warn before heat or cold starts to hurt. Borrowed: the edge and the ear say one thing at one time. (Wiki "Sanity", `docs/REFERENCE_DST.md` "Insanity tiers and hysteresis": whispers come in as sanity falls, and the last tier ends a little higher than it begins.) Borrowed: tiers that are heard, with room between coming and going. Ours is heard on the way up too, for a fire that works is worth hearing.

## Solo

One offline player hears all of it. The heart matters most to them, for nobody else will see their bar; the fire's half of D14 is the only half they have; and the boat that the hurricane took is their way home.

## Risks

- **Whoever goes in and out of the hurricane at a few points of Salud** hears the heart start and stop with each step. It is true each time.
- **A wound and bad food stop at 1 Salud**, and the heart beats for their last points as if they killed: ten beats, once. The HUD sees Salud fall and not what takes it. One point is as near to the end as there is, and the next pinch is it.
- **A guest's Salud comes by the network**, every 0.05 s. The pace is read over three seconds, so a late packet moves a beat by a breath at most.
- **Rain at 0.45 may be too much or too little** for somebody's speakers. It is one number in the bank.
