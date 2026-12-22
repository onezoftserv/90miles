# Design

## Reference games

- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has a carrier to signal. What they share is that a noise is a cost as well as a tool (DCSS `shout.cc` `noisy()`). Borrowed: the horn that calls the boat calls the guard.
- **Don't Starve Together** (wiki, "Seafaring"): boats are the players' own and nobody passes by. Nothing to borrow.

## Decisions

- **Noon is one hour, as the night's windows are**, and in full daylight a patrol sees a launch without a lamp. That is the price for not needing a fire.
- **By day the fire does not count.** Otherwise the mirror would still have no reason to be picked up.
- **The horn replaces the luck, not the signal**: the boat must still see you.
- **In hand, not in the bag**, so it is a choice at the moment of the hail.
- **The refusal reads the rule set whose clock holds** (`RouteRefusal._wanted`), so night says "Sin candela al lado no te ven." and noon "Te falta: espejo.".

## Risks

- A third hour a day makes the route easier to find. It still needs an item, a clear sky and the same 0.6 to stop.
