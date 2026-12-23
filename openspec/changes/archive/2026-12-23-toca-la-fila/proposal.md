# toca-la-fila

## Why

Everything a phone's player reads in a run looks like something to touch, and most of it was not. A trade, an answer, a set piece's choices, the raft's locker, the dominoes and the night sky were worked with two arrows and the hand, a row at a time; a talk went on only with the hand. The crafting list did take taps, on rows 2.9 mm high, and could not be pulled.

This is the third piece of 1.5.

## What Changes

- On a phone, a tap on a choice of any of those windows lights it, and a tap on the lit one does it, as the hand's button does. The crafting list already worked so.
- A choice is up to 28 of the picture's pixels high there (5.3 mm on a 6.5 inch phone) instead of 15, as far as its window has room.
- The locker's slots, drawn beside the rows, are the same choices.
- A half of the domino lock is twice as large. A tap takes it in hand; in hand, a tap over its middle turns it up and one under it turns it down.
- A tap near a star lights it, and a second one points at it.
- A tap on a talk's card, or on the capture's, goes on; a tap on a note closes it.
- The crafting list's names are 24 pixels high and are pulled up and down with the finger.
- A window that opens where a finger is already tapping takes no tap for 0.4 s, so that nobody answers a question they have not read.

## Impact

- Specs: `phone-play`.
- **Windows looks and works the same.** The rows' heights, the dominoes' size and the taps are behind `TouchNames.on`; a test measures the rows without it.
