## Context

`CallWindows.place` pushes a window up or down until it is clear, at the same distance to the side. `CallWindows.place_off` then keeps it off the players, the guards and their boats, and for that it does look to both sides. But it gave back `place`'s answer as good whenever nobody stood under it, clear or not.

`ChangeFloats._settle` tries over the body, under it and on both sides. With no room it goes back to "right over the head", without asking what already floats there.

## Reference games

- **Shattered Pixel Dungeon** (`effects/FloatingText.java`, its `stacks` by cell): texts over one cell are kept in a stack, and a new one pushes the older up. Borrowed: one row for each. Rejected: the push. Ours stay where they were born, or whoever is reading one loses the row (`las-letras-en-su-sitio`).
- **Brogue CE** (`brogue/IO.c`, `flashMessage()`): a message over the map takes the middle of the screen and waits. Rejected: here the game goes on under the words.
- **DCSS**: what is said goes to the message window and never lies on anything. Rejected for a call, whose place says who calls.
- **Don't Starve Together** (wiki, "Don't Starve Together"; `docs/REFERENCE_DST.md`): what is said hangs over the head of whoever says it, with nothing kept clear. Rejected: with a letter, two bubbles and a call at once there is nothing left to read.

## Decisions

- **D1. Beside, but only with no height free.** Over the speaker is where one looks for who calls. The nearest clear place to the side costs the way there, as it does for a place off somebody's figure, and the tail still points at the speaker.
- **D2. It stays there.** A window that stands well keeps its place (`las-letras-en-su-sitio`): when the letter goes, the call does not hop back.
- **D3. The rows go up.** With no room, a new line starts over the ones that are up, by the same rule as anywhere else, and only by that: the words, the prompt and the windows are not asked, for it has no place clear of them.
- **Solo.** The same with one player offline: a letter, a bubble and a companion or a guard who calls are enough.
