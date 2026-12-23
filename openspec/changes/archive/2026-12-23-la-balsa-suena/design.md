# Design: la-balsa-suena

*La balsa suena*: the raft is heard, and it is also what one says of a thing that creaks and holds.

## Decisions (each with its reason)

- **D1 One reader for the crossing.** `WorldSounds` was 700 lines and `RunSounds` heard the hull by one number. What a vessel does (its integrity, its leaks, its riders, its paddles) is one subject, so it has one file, built as the others: it reads what every peer already holds and writes nothing.
- **D2 A hit is what the leaks do not explain.** The host drains a hundredth of a point a frame and a client hears of it half a point a second at a time, so no fixed threshold serves both. The reader works out the most the open leaks can have taken since it last looked, and only a fall beyond that is a hit. The smallest real one, debris on a raft with bumpers, is well over it.
- **D3 What struck is read from the plan.** Every peer has the crossing's plan and its clock, so the beat nearest to now says whether it was sticks, a rock or a squall, with nothing sent. No beat near means a hull hit as before.
- **D4 The big ones sound the same on everything.** A squall or a waterspout on a car is water before it is tin.
- **D5 The stroke follows the hands.** `la-gente-se-mueve` tells the frame where the blade goes in (`PlayerLook.gesture_beat`), so a stroke is heard when it is seen, for every rider, and stops when they let go. A timer of its own would have drifted from the picture.
- **D6 A route's own voice is a `PlaceVoice`.** Islands already give a place a loop or a sound now and then as data. A vessel is a place that moves, so it uses the same resource, and the content validator checks it with the same rule.
- **D7 One crash when the raft goes.** Everybody goes into the water in that instant. Four splashes over the crash would bury it, so the crash has the splash in it.
- **D8 Motors sit with the beds.** A motor runs for the whole crossing, over the sea and under the tune. It is mixed as the sea is, not as the patrol's, which is a warning. For the same reason our own oars are a sound of their own: the squad's (`oar_stroke`) is written on screen as a warning for those who read the sounds.
- **D9 Tired, not sad.** Landing past the island is a defeat of a sort, and the owner wants people who laugh at theirs: the same tune, a third lower, as if played by somebody who had to swim for it.
- **D10 Funny materials.** The leak squirts, the rag goes in with a cork's pop, the car coughs and backfires, a fall is a belly flop. The crash is a table giving way at a party.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java`, the step in water: `Sample.INSTANCE.play(Assets.Sounds.WATER, 1, Random.Float(0.8f, 1.25f))`; `Chasm.java`: `FALLING`): borrowed, that the ground under the step names its sound and that a thing heard all the time never comes twice the same (our takes). Rejected: one splash for all that water does.
- **Dungeon Crawl Stone Soup** (`terrain.cc`, `fall_into_a_pool` and the item that falls in: "You hear a splash", or "a sizzling splash" in lava): borrowed, that what is heard says what fell and into what, and that it reaches those who do not see it.
- **Brogue CE** (`reference/BrogueCE`): silent; its log says what the water carried off. Nothing to borrow.
- **Don't Starve Together** (wiki "Leak", "Boat", "Oar"): a leak is a place on the deck that keeps draining until it is patched, and a stroke belongs to whoever rows. Borrowed: the running leak is a sound with a place, that stops as it is patched, so a lone player finds it by ear. Rejected: a stroke spoiled by rowing too early, which is a rule and not a sound.

## Solo

A lone rider hears all of it: their own strokes, leaks, falls and ropes. Teammates are the same sounds, placed where they are and softer.

## Risks

- **Nobody has listened yet.** Each sound was measured (its loudness over time, where its energy is, how far it is from every other sound of the game) and looked at as a spectrogram by two readers. The owner's demo page gets them.
- **The motor is heard for a minute and a half.** `RouteData.ride_voice.level_db` lowers it in one place.

## What the second reading changed (2026-12-22)

- On a joiner's screen a raft with two open leaks was struck once a second: the hull arrives once a second and only the last frame's drain was allowed for. What the leaks owe is added up until the hull changes.
- The windsurf board has no sticks of its own: a rock or a shark on it is heard and written as what it is.
