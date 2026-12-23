## Reference games

Only how the HUD shows what the game already knows; no rule is touched.

- **Shattered Pixel Dungeon** puts a picture of the level beside its number (`ui/MenuPane.java`, `depthIcon`), and what threatens in a tag of its own with a figure and a count (`ui/DangerIndicator.java`). Borrowed: the picture before the figure, and one small window for each warning.
- **Brogue CE** says the depth in words along the foot of its sidebar (`IO.c`, the "Depth" line) and **DCSS** the noise as a coloured bar (`output.cc`, `_print_stats_noise`). Both are right for a number that only goes up and down. Rejected for the crossing, which has two ends.
- **Don't Starve Together** draws the time as a dial with the moon beside it (wiki, "Clock"). Our clock is a strip already; the tide stands next to it for the same reason the moon does there: it turns with the days.

## Decisions

1. **A cell for each vessel, and never a common boat.** The dolphins, the turtle and the almendrón are what players tell each other about. The sheet's rides are in the order of `DataEnums.Vessel` and a test counts them, so a new vessel without its picture fails.
2. **The strip is 18 px tall, from 12**, and the line under it starts 6 px lower. Anything smaller made the palm a green blot. Two rows of words under a strip with its drift gauge end 113 px down, above the raft in the middle of the view.
3. **The last two rows of every picture are under water**: the strip draws the water over them, so the raft floats on it and the cays stand in it.
4. **Florida only over the Strait**, the final crossing. Before it, what is ahead is a cay, whichever it is: the strip does not tell which one.
5. **Six heights for the tide.** The last tide has fewer steps on every bar there is, and each gets a height of its own (test). An ordinary high tide is the fourth.
6. **The boat's window has no blink**, only the boat, as before. The window is what makes it read over a bright sea.
7. **Where the boat can't stand is worked out once**, as stretches of the band, joined when no boat fits between them. The old way moved it from one window to the next three times and stopped wherever it was.
8. The four rectangles' colours were each their own; all four are now in the master palette and drawn by one tool.
