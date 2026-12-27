## Context

`NameTag._under_a_sign` asks whether the prompt, or a plate, lies on the name by more than a touch, with the sign's rectangle made smaller by that touch. An empty rectangle made smaller has a size below zero, and Godot's `Rect2.intersects` answers anything for it, and writes an error.

Since `las-letras-en-su-sitio` a bubble chooses its side and its rows in its first quarter of a second and keeps both, because nobody reads a line that hops about and changes shape. `_mind_the_cut` is the way out for one that has been cut for half a second (`CUT_S`): the other side, if it is whole there. The wide rows (`dos-a-la-vez`, up to 256 px) were left to a bubble that opens.

## Goals / Non-Goals

**Goals:** a name goes only for a sign that is there; a line that nobody could read to its end can be read; whose a crab's joke is can be seen.

**Non-Goals:** the sea's line, its rows and its place; where a bubble opens; how long a line stays.

## Decisions

1. **The sign without a size is asked first**, in one place for the prompt and the plates.
2. **Wider rows are the last way out, after the other side**, and only when all of the line is read that way. A change of shape costs the reader their place in the line, so it is worth it only where part of the line cannot be read at all. It happens once in a bubble's life, because going back would cost it again.
3. **It is there at once**, as a change of side is. Walking from one shape to the other it would slide out of itself.
4. **The half second stays.** What only passes over the line does not change it.
5. **A crab's words go up, not its name down.** The name is over what the crab carries, and a name under the feet is read as somebody else's. A sign and the guards' boat have no name and stay as they were.

Measured with large letters, a rider who says something every 3.4 s over whole crossings of two seeds: cut for 2.4 and 2.8 s at the worst before, for 0.5 s after.

Reference games:
- Shattered Pixel Dungeon: `RenderedTextBlock.maxWidth` (`ui/RenderedTextBlock.java`) lays a text again when the width it is given changes. Borrowed: the words stay and the rows change.
- Brogue CE: `printTextBox` (`src/brogue/IO.c`) widens a box, a step at a time, until its words fit in the height there is. Borrowed: wider before cut.
- DCSS: the message pane (`crawl-ref/source/message.cc`) wraps what does not fit its width and asks for a key when the rows run out. Rejected: nothing stops the sea.
- Don't Starve Together (wiki page "Characters"): what a character says stands over their head with nothing of the HUD in the middle of the picture. Here the crossing's bar is there, so the words give way.

## Risks / Trade-offs

- A reader in the middle of the line has to find their place again, once, in a line that had a row hidden.
