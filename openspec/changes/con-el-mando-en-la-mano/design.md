# Design

## D1. The page is written by what asked for it
`LibretaCard.show_page` takes, for a page that names keys, what writes its body. The card writes it when the page comes out and again when `InputLabels.current` is another device. Pages with no keys are as they were.
Rejected: a page that leaves and comes back (it would lose its time), and closing the page on the first press of the other device (its reader would never see it).

## D2. On the ground, one question
`UsePlan.may_stand_self` already says whether the player lies there with nobody to help, and `UsePlan.stands_up` whether a slot would get them up. The bag asks the same two, so what shines, what the goal row says and what the host accepts cannot differ. With a teammate standing nothing changes: the teammate's hands decide.

## D3. Solo
Both are for the one player there is. In co-op the second also holds when the whole party is on the ground.

## D4. Reference games
- Shattered Pixel Dungeon: an item that cannot be used now is drawn faded in the quickslot (`QuickSlotButton.enable`, `ItemSlot.enable`). We dim the slot already; borrowed is doing so by what matters at that moment.
- Brogue CE and DCSS have no seconds on the ground; nothing to borrow.
- Don't Starve Together (`docs/REFERENCE_DST.md`): who falls becomes a ghost and others bring them back. Rejected here long ago; the last stand is ours.
