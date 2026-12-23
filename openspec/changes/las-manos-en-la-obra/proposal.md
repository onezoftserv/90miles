## Why

The owner asked for a full pass over the art, each thing by itself (2026-12-22). With the players' gestures in (`la-gente-se-mueve`), the arms move, but nothing is in them and nothing comes of it. From the running game: fishing is eight seconds of a person standing still and then a fish in the bag. A blow draws blood first and swings after, and the blade is a grey smear. Three to fifteen seconds at the bench show nothing, to the maker or to anybody else. The sand of a dig is two dots, and the mound does not give. Nobody has ever seen the food they eat. A coconut knocked down, a fish, a thing made and a gift go straight to the strip. Chests and caches change in one frame. Feet leave nothing on the sand, and the dust of a run is cream on grass and planks alike.

## What Changes

- **A swing in its order.** The tool goes back, the stroke crosses, and then the spark, the flash, the blood, the loot and the puff are seen. The hit itself is dealt when it always was. A blade cuts, a spear thrusts, a fist jabs and a thrown ball leaves the hand once and flies. Tools are drawn in quarter turns, never blurred.
- **Fishing is a scene.** The cast, the line and the float on the water, a nibble or two, the bite, and the fish coming out on the line, or a bare hook. The net opens, falls, sinks and is drawn in; the spear waits and strikes; the jug dips. It is drawn from the hold that is already sent, on every screen, and says nothing before the roll.
- **Work leaves something.** Four to six chips a stroke that fly, land and lie there while the work goes on; the mound, the chest and the palm give under it; the tool that does the work is in the hands.
- **What is made is on the bench**, on every screen: a sheet with the thing's shape that fills with the thing as the work goes. The row the host sends for a teammate's work now also names the recipe.
- **Food and drink are in the hand**, lifted to the mouth, a bite less each time, with crumbs or drops.
- **What is won flies to the hands**: a coconut from its palm, a fish from the water, what a thing gives, what was made, and a gift from a teammate's hands.
- **Feet mark the sand**, and dust has the colours of its ground. A runner who stops kicks some up before their feet.
- **Things open and land**: a chest or a cache shakes just before it gives, pops with a ring of dust and throws its contents out; a falling coconut speeds up and thuds; so does a falling body.
- **The hurt blink waits**: white for a twentieth of a second, whole until a fifth, so the blow is seen, then the blink. A fall is never blinked away.

## Impact

- Specs: art-pass (nine requirements added; "Work lands visibly", "A running body kicks up dust", "A swing shows what is swung", "A blow on a creature sparks" modified), coop-networking ("A teammate's work is shown" modified), survival-meters ("Hurt cue on the body" modified), crafting-inventory ("A taken item flies into the hands" modified).
- Code: `HandsLook` under `PlayerLook` with `FishingLook`, `ToolInHand`, `MakingLook` and `Mouthful`; `BodyTask`; `WorkChips`, `LidGive`, `PropPop`, `SandPrints`, `GroundDust`, `DrawnShift`, `TakeWatch`; `SwingArc`, `TakeFly`, `WorkFx`, `RunDust`, `HurtBlink`, `WorkShown`. Pictures: `tools/art/hands.py` and `hands.txt`, `fish` in `gestures.txt`.
- One value is added to a row that is already sent (the recipe at the bench). Nothing else is new between peers but the flight of an item, which used the message pick-ups already had.
- Drawing only: nothing here moves a body, spends anything, or changes a time, a roll or a hit.
