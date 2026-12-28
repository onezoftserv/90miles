## Why

`de-mano-a-mano` made what one player hands to another go from the hand that holds it into the hand that takes it. A second look at the film of it (2026-12-27) found seven cases left over in which the thing covers a face, is not seen, or is told wrongly:

- between two who stand side by side the thing is as big as a face and lay on the taker's;
- held out to somebody above in the picture it was behind the giver's head;
- whoever drank from a friend's hand, or had no energy left, stopped showing what they held out themselves;
- with three players, what came from the third turned the giver away from the one they gave to;
- a cup thrown to a friend with a full bag was drawn handed over, across the beach;
- a swimmer who gave the inner tube they swam in was drawn with two of them.

## What Changes

- **Between the two, not on them.** Beside somebody close by the thing is held nearer to oneself, lower on dry ground and over the eyes in deep water, and it goes into the near hand, small from half of its way on. While one is a tile or more to the side of the other the eyes of both stay in sight. When two hold something out to each other, both things are seen.
- **Upwards it is beside the head**, on the side of whoever it is for, and goes by that side. More than half of it is in sight, for a wader and a swimmer as well.
- **What comes the other way hides nothing.** Whoever holds something out keeps it in sight and stays turned to the one it is for, whether they drink meanwhile, take something from a third player or have something thrown to them.
- **With no energy left** they hold it out from where they crawl.
- **A cup that is thrown is a throw**, with the arm that goes back, the time and the height, also when it is drunk because the bag is full. Whoever drinks it does so once it is in their hand.
- **The one tube is drawn once.** Held out or on its way to somebody it is no longer round the giver.

## Impact

- Specs: art-pass ("Giving is seen", "What is won flies to the hands" modified).
- Code: `OfferLook`, `TakeFly`, `PlayerLook`, and in `CoopSession` one flag more in the message `show_sipped` (whether the cup was thrown).
- Drawing only: no rule, number of the game, text or sound changes. With one player offline: what an animal or a companion is given is seen in the same cases.
