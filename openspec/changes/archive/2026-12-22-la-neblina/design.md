# Design

## Decisions

- **D1 Cover that costs sight.** The fog is a chance as much as a threat: nobody sees you, and you see little. A player who knows it launches or crosses the beach in it.
- **D2 Dawn and nightfall, 2 minutes, warned 15 s.** Nightfall is when the searchlights come on, so it matters most there. A dawn bank is gone by about 10:30, before the midday heat. While it holds, the morning's own roll (the trade wind, the heat dome) is skipped, as with any weather that is running.
- **D3 It rolls by chain.** The mangrove gets the most, being still wet ground. The first sandbar teaches, the storm key has its hurricane and the final approach its last tide, so none of the three has it.
- **D4 The screen is the only sight rule.** Distances are drawn, never simulated: the host does not hide a creature from a player, and every peer sees 8 tiles round the body it watches. So nothing new is synced; a joiner reads the fog from the sky's state.
- **D5 No picture file.** The grey is a stepped radial gradient and a ring of puffs, drawn in the tinted world as the rain is. The warning and the lifting are steps of the same drawing, so the overlay reads the sky itself instead of being the weather's `vfx_scene`.
- **D6 Sharks by smell at sea.** The plan's chance shark is dropped when the vessel sets off in fog; its dice are still thrown, so the rest of the plan is unchanged. A landed fish may draw two sharks instead of one. The final crossing keeps its scripted sharks. Island sharks already strike only the bleeding, the spent or the lone, so they do not change.
- **D7 The cutter reads the sky as it is now**, not as it was at the launch: fog that lifts mid-crossing gives it its eyes back, and fog that comes in mid-chase loses it.
- **D8 A lookout refuses for free.** Taking 5 energy for a grey picture would be a trap, so the host charges nothing and every player reads why.

## Rejected

- Steering that needs a compass in fog (BESTIARY's counter): a crossing is under 2 minutes and already has the drift to fight.
- Fog that blocks the fishing boat's signal fire: a lone player with no raft may have no other way off.
- Slower walking in fog, as in DST's sandstorm: it would turn cover into a wait.

## Measured

Run bot, attentive, one player, seeds 1 to 20, the same build with the fog's chain weights taken out and with them: 16 wins of 20 without, 15 of 20 with. Ten of the twenty runs were identical (no fog rolled where it mattered). The difference is inside the noise of 20 runs. The bot does not wait for fog or use it on purpose, so a player who does gains more than it shows.

## Reference games

- **Don't Starve Together** (wiki: Sandstorm, Moonstorm): borrowed weather that closes sight to a small ring round the player and is worth waiting out or using. Rejected the slow walk, the gear that cancels it and storms tied to a place on the map.
- **Shattered Pixel Dungeon** (`actors/blobs/SmokeScreen.java`, `levels/Level.java` `updateFieldOfView`): borrowed the asymmetry, smoke that blinds enemies as cover. Rejected smoke that leaves the player's own sight whole.
- **Brogue CE** (`Light.c` `playerInDarkness`, `Time.c` `currentStealthRange`): borrowed darkness that helps the hidden and hinders the looker at once. Rejected halving a range: our patrols already have an on or off sense.
- **DCSS** (`losparam.cc`, half opacity of smoke clouds; `cloud.cc`): rejected clouds as cells with their own opacity. A whole-island weather needs none.
