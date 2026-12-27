## Why

Players who looked at the film of two people in one game (2026-12-27) saw two faults in what goes from one to another. The thing held out at the end of the arm jumped in one frame onto the giver's own face, stood still there and crossed at the height of the heads onto the face of the other, as if the giver took it back and wiped their mouth with it. And in deep water nobody held anything out: a hand-over or a rescue was a second of nothing, and then the thing was there over the giver's head.

## What Changes

- **From the hand that holds it into the hand that takes it.** What is handed over leaves the hand from the very pixel where it was held out, goes low between the two and ends in the taker's near hand. It holds for a gift, for two who swap, for a drink that a friend with a full bag has out of the hand, and a throw that is caught ends in the hand on the side it comes from. Whoever walks on meanwhile still gets it in one go.
- **In every frame somewhere, and once.** A guest who gave something saw an empty hand until the host had answered. Now it stays held out until then: from there it goes, or, refused, it is put away. The others put it away as it leaves and not when the giver says so.
- **Whoever takes something keeps hold of what they hold out.** In a swap the first thing to arrive hid the other for half a second.
- **Over the water.** A swimmer holds out what they give too, a bottle for a friend who is down as well: an arm goes out on the water and back, and the thing is held over the water line, clear of the ring of foam. Whoever faces us holds it out before that ring, not before their own face.

## Impact

- Specs: art-pass ("Giving is seen", "What is won flies to the hands" modified).
- Code: `OfferLook` (says where the thing is), `TakeFly`, `SwingArc` (says where the hand goes back to), one line of `CoopSession.show_tossed`, `PlayerLook.holds_out`, `InventoryStrip` (when the hand lets go).
- Drawing only: no rule, number, message or line changes. With one player offline: what an animal or a companion is given is held over the water as well.
