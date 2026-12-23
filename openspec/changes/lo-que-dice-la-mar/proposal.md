# lo-que-dice-la-mar: what the crossing and the routes say is so

## Why

A reading of every promise the game makes to a player against the code that should keep it (2026-12-23) found about twenty that the crossing and the routes do not keep. Each is small, and each costs trust: a player who gives a lanchero everything they own for "lo más bravo lo cruzan a motor" and then crosses the same sea has been lied to by the game, not by the lanchero.

- **The tows.** Whoever sold a push kept the crossing whole when the cut would leave under 60 s. The smugglers and the bale's owners, who cut 60 %, needed a crossing of 150 s and none is longer than 120: they never towed anybody. Yoyo and the outboard (35 %) needed 92 s, which half the raft's crossings at the middle of the run and most other routes never reach. The motor and the pay were gone all the same.
- **The calls.** On a board the row said to tie down, with nothing to tie to; on the fishing boat too, whose riders no squall throws in; a swimmer was told to shoo a fin; the cutter sent everybody to the floor, which hides nobody; a raft that had just broken told its rider to climb back up.
- **The routes' words.** The Gulf Stream asked one player for the compass, the charts and the skill its hint gives to "you" as a crew; the trade wind said "ahora es cuando" on islands with no way out under sail; hints promised a wind, a board each, oars and Ramón's advice that nobody gives; Caridad's light said it held a course it did not ease.
- **What is given at sea.** A gift, a landed fish and a mat's fish were lost with a full bag, and nothing said so.
- **What things do.** The raft's lamp did not light the deck nor show a rock sooner; the fogón ate the pot it said it cooked with; Experiencia's "cada golpe" left out the swell; Pesca's "pescas más rápido" left out the stern line.

## What Changes

- A tow or a push always takes its share of the crossing, down to a floor of 20 s, and leaves no beat a rider cannot be warned of. The last crossing's squall keeps the sky's time after one, and a crossing too short for the cutter blames no squall for it.
- A call asks only what its reader can do where they are: on a deck, on a board, in the water beside the vessel, in the water with none. The turtle dives; she does not break.
- The Gulf Stream counts what the riders aboard carry and know between them.
- "Ahora es cuando" for the wind only where a way out needs it; the beam eases every current it is said on; five hints, two descriptions and one line of Ramón's say what is so.
- What is given at sea and does not fit floats beside the deck, theirs to take back.
- The raft's lamp lights the deck by night and calls rocks and debris 1.5 s sooner; the fogón keeps the pot it is made with; the swell is eased by Experiencia; Pesca speeds the stern line.

## Capabilities

### New Requirements

- `crossing`: "A call its reader can obey", "The raft's lamp at sea".
- `escape-routes`: "A route's words are true of the route".

### Modified Requirements

- `crossing`: "The tow", "The Strait", "The cutter closes the coast", "The outboard", "A danger's call comes first", "What lies on the course is called", "The lookout's earlier warnings", "Caridad's beam on the final crossing", "Golpe de mar", "What the sea takes", "The sargassum mat", "Stern line", "Encounters at sea".
- `escape-routes`: "Ride the Gulf Stream", "The raft's variants", "El fogón de lata".
- `weather-daynight`: "What the weather is good for".
- `crafting-inventory`: "Light recipes and the raft's lamp", "A remainder with no room", "The pot".

## Impact

- `game/scripts/crossing/` (new `crossing_calls.gd`; overboard, encounter, troll, swell, cutter, estrecho pass, tuning), `game/scenes/crossing/`, `game/scripts/npc/lanchero_tow.gd`, `game/scripts/routes/`, `player.gd`, `raft.gd`, `caldero.gd`, `weather_watch.gd`.
- Data: the three tow files, `crossing_tuning`, `crossing_text`, `cutter_tuning`, `cutter_us_tuning`, `overboard_tuning`, five chains, two routes, two recipes, one POI, `ramon_talk`.
- The message formats do not change. A lone player offline plays by the same rules, and each rule has a test with exactly one.
