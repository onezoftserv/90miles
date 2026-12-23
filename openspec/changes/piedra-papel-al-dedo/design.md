# Design

**No mechanic changes**, so no reference game bears on it: `a-quien-le-toca` has its own notes.

**D1. The mode of the glass, not a window.** The glass shows the arrows and "back" when the player's hand is held by the HUD (`hud_holds_interact`). The hand game holds it too, so that the interact key does not pick a coconut, and says so in `InventoryStrip.hands_taken`. The glass now reads both. Drawing three new buttons with a fist, a palm and two fingers was the other way: a player would look for them in five seconds, and the line on screen already names the three by the pictures they have.

**D2. Lit, as the crouch is while it stays down.** Yellow means "this is on now". Three at once is seen from the corner of the eye.
