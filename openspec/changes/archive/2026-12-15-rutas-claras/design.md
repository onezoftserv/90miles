# Design: rutas-claras

## Context

Every check already lives on the host: `IslandRoutes.start_for` (requirements, the carrier's care, the lashings, the patrol's eye, the riders, the boat's roll) and `RouteSighting._on_interacted` (freeing and feeding). What is missing is the words. `ConditionCheck.first_failing` already names the failing condition (the item strip uses it for "Te falta con qué abrirlo"), and `CoopSession.give_refused` already shows how a host refusal reaches the asking client's HUD.

## Decisions

- **Reasons are keys, not text.** The host sends a `HudText.refusals` key, an id and a number (`receive_refusal(route, key, ref, amount)`); the sender writes the line in its own language. The host never sends prose, so two peers in two languages each read their own, and an unknown key from a newer host reads "Ahora no se puede.".
- **The first failing rule only.** One reason per refusal, in the order the data lists the requirements, then the rider rules for a swimmer route. The dolphins at noon say the dawn, not the dawn and the sky.
- **Words per condition kind.** Clear sky, a named weather, the four day phases, an hour window, an item, a fire, a meter with its number, a status (negated), a structure; every other kind reads "Ahora no se puede.". The lashings refusal sends nothing: the launch prompt already says it every frame.
- **The hint on discovery, not on landing.** A route is found by seeing its carrier or meeting its conditions (the pod at dawn, Vieja's net, the trade wind felt, the charts in hand), which is when its hint is useful. Each finding is told once, to every peer, through `route_found`; a player away from the island hears none.
- **Hints page instead of being cut.** The notice row holds two rows of 50 glyphs. A hint longer than that (the Gulf Stream's is 124) shows as pages of two rows, 6 s each; a refusal shown meanwhile delays the next page.
- **The care prompt for everyone.** `RouteSighting.usable_by` no longer hides the feeding from a player without the item; the prompt adds the step's need with a count, and the empty-handed hold sends `route_item` for the step's first item. Hiding the prompt was the reason nobody learned what Vieja eats.

## Reference games

- Shattered Pixel Dungeon, `windows/WndInfoItem.java` and `actors/hero/Hero.java` `actMove`/`GLog.w` (a refused step writes why in the log, "You can't…", rather than doing nothing): borrowed: a refused action always says why, in a line. Rejected: a scrolling log; this game has one notice row.
- Brogue CE, `Items.c` `itemDetails` and `Movement.c` `playerMoves` (a blocked move prints the obstacle's description; item details list what an item needs): borrowed: the reason names the specific missing thing.
- DCSS, `travel.cc` and `misc.cc` `mpr("You can't…")` prompts, and `describe.cc` `get_item_description`: borrowed: requirements are told at the moment of trying.
- Don't Starve Together, wiki pages "Examine" and "Characters" (characters speak a line when an action fails: "I can't do that", "It needs fuel") and "Boat" (the steering wheel and mast tell what they need): borrowed: a spoken, character-voiced reason for a refusal. Rejected: per-character lines; the reasons here are shared HUD words.

## Risks

- The care prompt now shows to a player standing by Vieja with no fish, so a press near her reaches her rather than something else close by. Her hold is 1 s and an empty-handed one only prints the line.
