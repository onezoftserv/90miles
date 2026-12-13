# Proposal: los-prismaticos

## Why

The harsh review of 2026-12-12 (main 8edb713, reef-and-finale F5, first-hour F3) found the binoculars swim offered on the sandbar and on 37 of 160 reef islands, while no binoculars exist anywhere in the world: no island, cache, cave, trader, flotsam table or starting kit lays them. On those islands one of the route slots is dead. Its tests pass only because they hand the player the item. And were they found, on the last island the swim would drown its swimmer: 100 energy at 1.2 a second does not last the final crossing's 122 s or more. The binoculars' use verb also reads "Prender" (switch on).

## What Changes

- **Binoculars to find.** An island that offers the swim lays one pair of binoculars as a route find (as the wreck's nails and the Gulf Stream's charts are laid): on the sandbar and on every reef island that rolls the swim, at least 10 tiles' walk from the landing.
- **Found with the binoculars in hand.** The swim is found when a player holds binoculars on a clear day; its hint then shows: "Con los prismáticos y el día claro se ve la próxima cayería. Nada quien tenga la energía al tope."
- **Not offered for the last crossing.** A route may say it is not offered on the journey's last island (`RouteData.offered_on_last_island`); the swim says so. There the island offers it to nobody, lays no binoculars, and binoculars carried there say "Aquí eso no sirve de na'."
- **The verb.** The binoculars are used with "Otear" ("Look out"), a use action of their own.

## Solo

Works with exactly 1 player, offline: a lone player finds the binoculars on the sandbar, reads the hint on a clear day and swims to the coast cay. 1-player tests in `test_los_prismaticos.gd`.

## Capabilities

- Modified: `escape-routes` ("Route finds").
- Added: `escape-routes` ("Routes the last island does not offer").

## Impact

- Data: `routes/binoculars_swim.tres` (finds, discovery, last island), `chains/reef_traps.tres` (its hint), `items/binoculars.tres` (verb), `hud_text.tres` (the verb).
- Code: `RouteData.offered_on_last_island`, `IslandRoutes.setup` (the last island), `SandbarIsland` (passes it), `ItemUseData.UseAction.LOOK_OUT`.
- Tests: `test_los_prismaticos.gd` (new).
