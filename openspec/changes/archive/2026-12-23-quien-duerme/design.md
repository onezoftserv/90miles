## Context

`RestKeeper` holds every peer's rest state on every peer and tells `RestOverlay` what to write over the closed eyes. The people's looks already have a frame of someone asleep where they sat (`nap_down`), which is what the others see on the sand.

## Reference games

- **Don't Starve Together** (wiki pages "Tent", "Sleeping", "Straw Roll"): the screen fades while time passes quickly, and the sleeper is shown asleep with drifting "Z"s. Borrowed: whoever sleeps is on show while the night goes by. Our own people, fire and drawing.
- **Shattered Pixel Dungeon** (`effects/EmoIcon.java`, its `Sleep`): the mark of sleep rises from the sleeper's own head. Borrowed: the "z" start at the head of this player's figure and no longer beside the title.
- **Brogue CE** (`autoRest` in `Time.c`): resting passes the turns with the map in view, so what comes is seen. Rejected: with us the closed eyes are the price of the night, and the picture shows nothing of what goes on outside.
- **DCSS**: a rest is a line in the log and a bar that fills. Borrowed from the idea of the bar: the day's strip, which the player already reads on the clock.

## Decisions

1. **The people, not a new drawing.** The figures, the fire, the palm and the bed are the game's own at twice their size, so a new pinta or a redrawn bed is in it with nothing to do.
2. **Only what this player knows.** The picture shows who rests (told by the count already) and nothing of the island: no creature, no weather.
3. **This player first, next to the fire.** The rest of the party sits outwards from it, and the fire burns in the middle.
4. **At the table the eyes are open**, so there is no picture. Its lines go to the window where hints stand, and a short line goes under them.

## Risks

- A figure's frames are made the first time each look is seen; the look is on the sand already, so it is in the cache.
