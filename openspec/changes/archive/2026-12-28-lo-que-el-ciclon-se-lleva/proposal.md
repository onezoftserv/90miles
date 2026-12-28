## Why

Eight players filmed real runs (2026-12-23) and listed what happens without being seen. Two of their findings meet a new player in the first minutes: the first fire burned behind the board of the first cay's sign, because a site keeps clear of the bench's picture and of nothing else, and whoever stood close behind a house was gone. The others are the hurricane's. It is the run's one weather boss, and what it takes was taken between two frames: raft, boat and rain catcher whole, then bare sand and an empty site, under the storm's own bar. A raft tied down for it looked like one that was not. The boat got its tarp in one frame. What the storm leaves lay on dry sand from one frame to the next. And its first frame was paler than the one before, though the storm darkens the key.

## What Changes

- **No site is laid out of sight.** The cells behind a sign, a building, a palm or a tall piece of scenery, and those right behind or right before something built, are taken only when no other cell within 2 tiles is free, as the cells behind the bench already were.
- **The press after the order is the site's when it lies within reach**, also when it was laid beside whoever ordered it and the bench is nearer.
- **A sign hides nothing**, whatever its height: it turns see-through round people, fires and finds behind it.
- **Whoever stands behind a building is seen from the first pixel past its foot.** `lo-que-quedaba-suelto` made it so; here every building the game draws is held to it by a test.
- **The hurricane is seen to take what it takes**: an untied raft lifts, comes apart and its pieces are dragged over the sand into the sea; the rain catcher and the solar still tumble off; the family's boat drifts out and is gone. Between one and two seconds each, then the empty site shows. The storm's bar waits for it when it would cover it, the player's line while any of it is in the picture, and the joke of a first hurricane comes after that line. Out of the picture nothing is drawn.
- **A tied raft looks tied**: ropes from its corners to pegs in the ground, as long as the rule holds it tied.
- **The family's boat gets the puff of finished work** as its tarp goes on.
- **What the storm leaves comes out from under the sea**: each find is laid as the water leaves its ring, and is seen, and offered, as the water's edge passes it. Nothing is seen lying on the standing sea either, for whoever goes on with a run or joins in mid-storm. What lies farther in is laid while nobody has it in view, or is dropped there by the last gust.
- **A storm's first pale sheet and thick rain come in** from the side. A gust that is already half way over the view as the storm breaks shows only in its streaks and in the palms, and is heard.

## Impact

- Specs: crafting-inventory ("Placing a build site" modified), art-pass ("What lies behind a big picture shows" and "A storm's gusts are seen" modified; "The hurricane is seen to take what it takes", "A tied raft looks tied" and "The boat's tarp goes on in a puff" added), weather-daynight ("Hurricane boss" modified: when its finds are laid; "What the storm leaves is uncovered" added), ui-shell ("Telling the hurricane" modified), player-movement ("A site goes before its bench" added).
- Code: new small files `CoveredGround` (`game/scripts/levels`), `StormFinds` (`game/scripts/world`), `StormTaken` and `RaftMoorings` (`game/scenes/art`); a few lines each in `SitePlacer`, `Workbench`, `InteractionPicker`, `GridTerrain`, `SandbarIsland`, `SeeThrough`, `StructureLook`, `DecorLook`, `RouteSightingLook`, `SightingArrival`, `TideCreep`, `WindGust`, `StormOverlay`, `RainOverlay`, `StormBar`, `HurricaneWatch`, `AlbumKeeper`, `WorldItem`. `Raft` itself is as it was.
- The host's rules change in three places: where a site goes, which of a bench and its site gets a press, and when the storm's finds are laid (at most a minute earlier, never twice). All the rest is drawing; nothing new is sent.
- No new text, no new picture: the wreck is drawn from the raft's own sheet and the crossing's planks and splinters.
