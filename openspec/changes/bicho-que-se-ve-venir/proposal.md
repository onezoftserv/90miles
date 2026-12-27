## Why

Films of play, frame by frame (2026-12-23), showed that a fight with an animal cannot always be read. In the coils of a boa a scrap of paper lay over the player's own face. The prompt for the meat named it before the blow was seen to land. A crab took a coconut out of the bag and nothing left the bag and nothing reached the crab. The boa squeezed a player from a tile away, round nothing. Two raiders stood on one spot and were one crab that bit twice. A blade went through a leaping dog and did nothing. A dog that circled turned its face to the camera every few frames. The mark of a noted ray lay over the player's face. And a guest was hurt a third of a second after the claw had gone home. Each is small, and each one hides or gives away what the player is looking for in that second: who does what to whom.

## What Changes

- **Notes are for an animal in peace.** No scrap and no count while it warns, bites, holds, goes back under or flees, nor while the one who writes is held or for 3 s after they were hurt or swung. The scrap never lies over the writer's own head, and a mark of the notes that would lie on a player's figure is drawn under it.
- **What falls out of a beast is offered when it is seen**, on each peer by its own picture.
- **A theft is seen.** The thing flies from the hands to the thief, which carries it over its claws, in its mouth or in its beak until it is home, has eaten it or drops it.
- **The boa is round the one it holds**, sliding there from its hole and back.
- **Two animals on one spot are drawn side by side.**
- **A stroke that found nobody at the press looks once more as the blade crosses** (a rule, on the host): once a swing, for the hand and every weapon.
- **An animal turns only when the new side has lasted**, so a dog that circles shows its side.
- **A bite keeps its claw or jaw on a guest until the harm comes.** The rule and its wait are as they were.

## Impact

- Specs: ui-shell ("Apuntes" modified), art-pass ("A theft is seen", "The boa goes round the one it holds", "Animals on one spot are told apart" added; "Long animals turn", "A bite reaches the one bitten", "A swing, then its blow" modified), player-movement ("The attack button" modified), creatures-ai ("Loot flies out of a kill" modified).
- Code: new small files `CarriedLook` and `ThiefFly` (`game/scenes/creatures`), `PickupHandle` (`game/scenes/items`), `Elbowroom` and `CoilSlide` (`game/scripts/art`); a few lines each in `ApuntesKeeper`, `WorldItem`, `Creature`, `CreatureLook`, `FallenLook`, `CreatureBeats`, `SideTurn`, `CreatureAnim`, `SwingArc`, `Pelea`, `CoopSession` and the thieves' brains; numbers in `apuntes.tres`, `creature_motion_tuning.tres` and `creature_art.tres`.
- One rule changes: the second look of a swing. Everything else is drawing, or what a peer offers its own player.
- Sent: three small values with a creature that steals, only when they change, and one message for a swing that struck on its second look.
