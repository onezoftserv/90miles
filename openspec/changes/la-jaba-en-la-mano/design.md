# Design

**Reference games.** Shattered Pixel Dungeon keeps a few large quick slots in its toolbar and the whole bag in a window of large squares, and a long press on a thing tells more about it (`Toolbar`, `QuickSlotButton`, `WndBag`, from memory, not read again for this change). Borrowed: the long press that reads. Rejected: the bag in a window of its own, because here a run does not stop while it is open, and because our bag is one row of 12 to 16, which fits the glass. Brogue CE and DCSS list the bag by letters, for keys. Don't Starve Together's bar is one row at the foot of the screen, as ours, made for a mouse and a gamepad; it has no phone version to learn from.

**D1. On the glass, and not in the picture.** The picture has 640 by 360 pixels, and a drawing of 16 by 16 can only be shown there at its size or at twice it, which is taller than the row. The glass is drawn at the screen's own pixels, so each of the drawing's can be five of them, on a phone where the picture's are three. The row keeps its height and its place, so nothing over it moves: the item's line, the notices, the card and the windows are where they were.

**D2. The strip still knows, the glass only draws.** `TouchBag` asks `InventoryStrip` what each slot holds, how it is dimmed, whether it is worn, turned, a cure, and how far a use has gone, and tells it which slot was picked. `put_on_glass(row, room_end)` tells the strip where the row is; it stops drawing its slots and keeps the backdrop, the line and the weight round that row. `strip_rect()` answers with the row, so that everything that keeps clear of the bag still does. A test measures the strip without it.

**D3. As wide as there is room.** `TouchControls.bag_room` measures between the stick at rest and the first button that reaches down to the row. On a 20:9 or 19.5:9 phone every bag has its 36 pixels from slot to slot; on 18:9 the bag of 16 has 33, and on 16:9 the bag of 12 has 36, that of 14 has 35 and that of 16 has 31. Only a phone with no bars, a camera hole at the thumb's side and the widest bag gets less than a computer's 28.

**D4. Pick, and nothing else.** Picking a slot costs nothing and can be undone by picking another, so it happens as the finger lands and as it slides, with no second tap. A tap on the picked slot does not use it: a coco drunk by mistake does not come back, and the bag button is there for it, under the thumb.

**D5. Resting reads.** `card_on_glass` shows the card for as long as the finger stays, whatever "one press" says of the card's button, which stays where it was.

**D6. When the bag is not on the glass.** Under a menu, on the watched teammate's screen, at a summary or behind the line of a load, the strip has its slots back and draws them under the menu's shade, as on a computer. While the screen fades (sleep, a landing) the glass's bag fades with it.

**D7. With no bars.** The hand stays in the corner. The bag button and the crouch stand in a ring over it, clear of the row; back takes the bag button's place while a window is open, and the window's arrows stand over the hand. `SiteArrow.frame`, which was a constant, is what the arrows at the edge of the picture go round, and a phone makes it smaller: they are hidden by a window they would touch, so they could not simply be told to keep clear of ten buttons.

**Not here.** The map and the libreta, which are next.
