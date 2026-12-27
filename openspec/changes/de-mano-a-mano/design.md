# Design: de-mano-a-mano

## Context

`se-te-ve-en-el-cuerpo` gave the held-out thing a place at the end of the arm (`OfferLook`). The flight that brings it to the other (`TakeFly`) is older and began and ended at one fixed place over the middle of the body, 12 px up, which is the chin. The film that shows it is of 2026-12-27: a gift by day (frames 1108 to 1119), a swap by night (1176 on), a hand-over (664 to 682) and a rescue (761 to 794) in deep water.

## Reference games

- **Don't Starve Together** (our notes from its wiki, `docs/REFERENCE_DST.md`): the flight into the hands is an idea that `el-recogido` took from it. The notes say nothing of how a gift between two players is drawn, so nothing more is borrowed.
- **Shattered Pixel Dungeon** (`sprites/MissileSprite.java`: `reset`, `setup`): a thrown thing goes from the middle of one figure to the middle of the other, whatever each does with its arms. Rejected: that is the fault we had. **Brogue CE** (`throwItem` in `Items.c`) moves the thing cell by cell from the thrower's cell. Rejected: nobody there has a hand. **DCSS** has no figure that hands another a thing on the map, so there was nothing to read.

## Decisions

- **D1. `OfferLook.point` and `OfferLook.hand_of`.** The first says where the middle of a held-out thing is from the body, the second where it leaves the hand of a body now: from the place it was last drawn at, else from where the arm would get to. The picture and the flight ask the same function, so they can't come apart again.
- **D2. It ends in the near hand** (`TakeFly.NEAR_HAND`), the one of a body that reaches out (the stroke of `work`), on the side the giver is on. Seen from behind that is the hand at the side of the body. A throw ends there too, and starts in the hand that goes back for it (`TakeFly.thrown_from`, `SwingArc.HANDS`), not over the face. What comes from no hand, a thing off the ground, a coconut, a fish, still ends at the middle.
- **D3. From hand to hand it goes low and at once**: 2 px up and 0.16 s. The old hop was made for things that come from further off, and between two who stand together it only lifted the thing to their faces. 0.16 s is less than the reach of whoever takes it (0.2 s), so the body no longer straightens for a frame between the reach and the dip. A drink thrown to a friend with a full bag is told by the same message and comes from tiles away: past 24 px it has a throw's time and height.
- **D4. The hand lets go when the host answers.** The giver's own screen ended the hold as it asked, and the flight came a round trip later: over a real line, a tenth of a second and more of nothing. `InventoryStrip` now keeps it held out until `item_handed`, `item_sipped` or `give_refused`. If no answer comes, `Giving` ends the hold by itself as it always did. The others hear that the hold is over only after the gift, so on their screens `hand_over` ends it. Rejected: starting the flight as one asks, which would show things given that the host refuses.
- **D5. Behind whoever turns their back.** Who hands something to somebody behind them in the picture holds it on the far side of their own body. The flight goes there too, between the two, by the row it stands on, as `PutFly` does.
- **D6. Over the water.** `holds_out` was true for a body on its feet or crouched. A swimmer has the arms on the surface (`float`), so the frame with the arm out is held when the arm reaches and the other when it does not. The thing is as much lower as a wader's (`hands_drop`), but beside a body it never goes under the water line (`DRY_Y`): lower, it lay in the sea and cut the ring of foam. Whoever is still coming up, ducks, swims on or goes down shows nothing.
- **D7. Whoever takes keeps hold.** The reach is the same frame of the body as the work of holding out, so what is held out stays.

## Alone

With exactly 1 player, offline, there is nobody to hand anything to but a companion or an animal, and there is no flight there: what goes at a press is held out for a moment. In the water it is seen now as well, the bait for a shark first of all.
