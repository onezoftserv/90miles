# Design

**Reference games.** From memory, not read again for this change: Shattered Pixel Dungeon's title on a phone lying down puts its buttons in two columns under the logo, with the small ones (settings, about) lower and narrower. Borrowed: both. Its game menu is one column of rows as wide as a hand. Rejected for our pause menu, which has up to nine buttons: 32 pixels each would fill the picture and hide the run. Don't Starve's phone edition keeps the computer's column at one side of its title. Rejected: held in two hands, a phone's far side is the other thumb's.

**D1. The column stays, only its places change.** The shell gives the focus back to the button that opened a screen by looking for it in the title's column, and "Hospedar partida" is found there too. Moving the buttons to other boxes would need changes in the title's own script. So they stay in it, and after the column has put its children in place the phone's layout puts them in theirs.

**D2. The hint stands still.** On a computer the panel moves beside the button under the mouse. A finger has no such moment: what it chooses it has already pressed. The panel says what the first button does, which with a run waiting is which island and which day it goes on from.

**D3. The goal is measured with its own letters.** The title makes the goal's plate as wide as its words, with the small letters' widths. On a phone the plate is measured again with the large ones each time its words change.

**D4. The most each may hold.** The tests fill the title with a run waiting, a goal of two rows, the longest failure and every button's line; the lobby with four names, three addresses and a line over them; the pause menu with every button and both lines. Somebody who knocked and could not come in (`quien-toca`) is told in the place of the note about the network and of the journey's line, which come back when that line goes: all of them together are taller than the picture. `FingerChecks.slips` finds nothing in any of them, on a phone with bars at its sides and on one without.

**Solo.** One test leaves a run alone from the pause menu and goes on with it from the title, all by taps.
