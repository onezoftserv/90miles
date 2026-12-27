# Design: la-cama-de-verdad

## References
`reference/` was not cloned for this change. In Shattered Pixel Dungeon, Brogue CE and DCSS a rest is one key and anything that hurts interrupts it, and so do the screens over the map in play: the idea that a hit takes a reader back to the game is that same one, written from what is widely known of them and not from their code. In Don't Starve Together (`docs/REFERENCE_DST.md`) players hand each other food and it goes to the bag. No code, data or text is taken from any of them.

## Decisions
- **D1, the button has to come up.** The host marks a player who lies down with interact held, and forgets it when the button comes up. A step or a run gets them up all the same.
- **D2, only the hurricane's hint steps under.** Any other hint still waits for the window on its strip to leave; the hurricane's bar stays for as long as there is something to wait out.
- **D3, while it blows nobody is sent out for water.** While it blows, only a friend under cover, with the drink in the bag, comes first. Going out for water would leave two on the ground. The friend may lie under another roof or in another pit: the drink is in the bag and the way is short, so they are sent. One who lies in the open is passed over. While it is only announced any friend comes first.
- **D4, a hit is 2 health in one frame.** Thirst, a burn or the storm's own wear take far less and end no talk. A closed talk can be asked for again, as after walking off.
- **D5, a cup and not a coconut.** What is drunk from the hand is what is drunk at a full bag by a well (`BagRoom.sip_of`), and only if it takes a second at most: a coconut has to be opened. The giver pays the cup, so it is drunk only by somebody thirsty enough for all of it.
- **D6, solo.** The bed, the hint and the talk are the same for one player; there is nobody to raise or to hand to.
