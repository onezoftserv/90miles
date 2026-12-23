## Context

`CompanionBadge` painted its bars in its own `_draw`, and a control's drawing lies under its children, the window among them: the bars had never been on the screen, and the tests read only their numbers. `KeysScreen` was the only list of the menus not drawn as the others are since `a-la-entrada`. `SkyView` filled two rectangles. `AparecidosView` drew the figure from three rectangles and the shape in the water from two. `CreatureMood` wrote with `ThemeDB.fallback_font`.

## Reference games

- **Shattered Pixel Dungeon**: `windows/WndKeyBindings.java` gives the list a row of titles that stays while the rows scroll, and thin lines between the columns (`BindingItem`). Borrowed: titles that stay over their columns. Rejected: the lines and three columns of the keyboard; the banded row of our Controles card does the same work with one.
- **Brogue CE**: `IO.c` (`printMonsterInfo`) draws a creature's own glyph beside its name, with its health bar under it, in the side bar. Borrowed: the companion's own figure beside the name. `getCellAppearance` under hallucination swaps a real creature's glyph for another's. Rejected: what stands there in our game is never replaced; a phantom stands where there is nobody.
- **DCSS**: `output.cc` (`_monster_list_entry`) puts the same tile in the list that stands on the map. Same idea as Brogue's, borrowed once.
- **Don't Starve Together** (wiki page "Sanity"): what a mind at its end sees are dark shapes with a body of their own, hardly solid. Borrowed: a figure one can see through and that has a shape. Rejected: that they can hurt; ours never touch the run.

## Decisions

1. **The head is cut, not drawn.** `CompanionBadge.head_of` finds the figure's first drawn row and takes 18×18 pixels from there, so a new companion has a head on their badge the day they have a figure, and a changed hat changes in both places.
2. **A badge is 24 px tall, three more than before**: a head needs 18 and the window's edge 3 on each side. Three badges, the most there are, still end over the inventory.
3. **The bars are drawn by a child over the window**, with the ramps of Salud, Sed and Hambre themselves, not a copy of their colours.
4. **A key is a key in both looks.** The cap is cream with a brown lip on paper and on the dark run window, so `MenuLook` has nothing to swap. The key that waits is the same cap pressed down, yellow.
5. **The Milky Way is worked out, not painted**: the shader asks how far each pixel lies from the plane of the galaxy, from the galaxy's true pole, with the same turn the stars have. It rises and sets with them. It is drawn again each half degree the sky turns, which is every two seconds of the panel at the most.
6. **A phantom comes from the game's crowd** (the other balseros' looks), in three tones by how light each pixel is. None has a name in the game: the requirement "never a named person" stands, and a test reads the list. Which one is the slot's, so nothing new is thrown.
7. **The pencil, not a clock or an eye**: the eye already means the patrol, and a ring already means work held on a key. The line's rises and falls are the table's (`line_hand`), so nothing is thrown for it.
8. **`HudStyle.words_of` holds the aside together**, not the texts: it is where a key's name in brackets is already kept whole, and every row of the HUD goes through it.

## Risks

- A companion whose figure is taller than its frame's first row would lose a hat. The test cuts every companion's head and wants it inside the frame and with more than a hundred drawn pixels.
