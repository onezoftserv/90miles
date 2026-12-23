# Design

**Reference games.** Shattered Pixel Dungeon was made for a finger: its windows are columns of large buttons, one tap each, and a tap outside closes the window (`WndOptions`, `Window`, from memory, not read again for this change). Borrowed: every row is the button. Rejected: one tap, because our rows are lower and what they do (give away the letter, take the wall down, spend ten nails) cannot be undone, and a tap outside that closes, because outside is where the thumb goes back to the stick. Brogue CE and DCSS are played with keys. Don't Starve Together's phone and pad menus light first and do after, from memory too, which is what this does.

**D1. Light, then do.** The rule is one for every window: what is lit gets done when it is tapped. The first choice is lit when a window opens, as on a computer, so an answer that is already lit takes one tap. The hand's button still does the lit one, and the arrows stay, for whoever prefers them.

**D2. The windows tell where their choices are.** `HudHoldPanel.choice_at(row)` says which choice a row belongs to, and `choice_rect` where that choice is. The room a finger needs goes over and under the choice's words and never between two rows of the same one. How much: 28 pixels for each, less where a window would pass 226 pixels, which is where the meters begin. The locker's seven choices are 23 high, and the eight of the trader who sells most are 17; every other window has the 28.

**D3. The finger's part is the phone's.** `FingerPanels` finds the open window under the finger, asks it what is there, and calls what the window's own keys call. `PhoneFrame` asks it after the touch buttons and before the pointer. A computer never makes one.

**D4. Pulled, not flicked.** The crafting list keeps its highlight on show (`la-lista`), so pulling it moves whole rows and takes the light along when it would leave. A glide would run past what the player is reading.

**D5. Just opened.** Whoever taps through a talk is still tapping when the question comes, in the same place. For 0.4 s the window takes the tap and does nothing with it.

**Not here.** The map and the libreta, whose pages want their own layout, and the menus out of a run (`a-la-medida-del-dedo`).
