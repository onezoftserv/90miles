## Context

The HUD is drawn on a 640x360 view at a whole-number scale (agreed for the whole art pass) with the window kit of `hud-window-kit`, whose dark windows stay. `letra-propia` made every line about 40 % shorter, so the rows have room they did not have.

## Reference games

- **Shattered Pixel Dungeon**: `ui/InventorySlot.java` (`item`) paints a slot's background by what is in it: one tone at rest, a lighter one for what is worn, tints for cursed and unknown. Borrowed: the slot's own colour says something before the icon is read; ours says full or free. Rejected: tints for more states, because the icon is dimmed already when it can't be used. `ui/StatusPane.java` draws the health bar from the picture sheet and writes the number inside it at half size; rejected, the number stays beside the bar at full size.
- **Brogue CE**: `IO.c` (`printProgressBar`, `refreshSideBar`) writes the label inside the bar and darkens every other row so that stacked bars stay apart. Borrowed: the thicker raft bar has a darker bottom row. Rejected: words inside the bars; at 7 px tall they can't be read.
- **DCSS**: `output.cc` (`_print_stats_hp`) keeps caption, number and bar in fixed columns, caption in one colour and number in another. Borrowed (kept): the fixed grid; the day's number in cream and the phase's word in grey follow the same rule.
- **Don't Starve Together** (wiki page "Day-Night Cycle", and `docs/REFERENCE_DST.md` "Day, dusk and night clock"): the clock is one piece at the edge of the view, its parts coloured by phase, so how much light is left reads at a glance; the meters are pictures first. Borrowed: a picture for each meter and one clock piece. Rejected: round badges that show the number only when pointed at; ours keep word, bar and number.

## Decisions

1. **A picture and a word.** The word stays, because a new player has to learn the picture, and the label carries the warning colours. Six shapes, not six colours of one shape, so a color-blind player finds them too.
2. **Full is lit, free is dark.** The well was light grey so the icons' black outlines read on it (5:1 or more). Sea blue `#4a85a8` keeps 5:1, stands away from the browns, greens and reds of the items, and is no longer the brightest thing on the screen. A free slot is the window's own dark with a thin frame, so the strip reads as "five things, seven free".
3. **One window in the middle.** 228 px wide, centred at x 320. The day's strip and the way's track start at the same x, so time and distance read one over the other. The strip is 72 px, 10 s a pixel, which is easier to test and to read than 15. The phase word moves beside the day, where it belongs ("Día 2 Tarde"), and the time left stays by its mark.
4. **As wide as its words.** The windows beside the strip and the weather's grow and shrink with what they say. The top window and the meters keep a fixed size, because their words change all the time and a frame that breathes draws the eye.
5. **Teammates narrower.** Names and states are in the narrower letters, so the block loses 24 px and the bars gain 12.

## Risks

- Other pieces that keep clear of the old rects (the needle, the tide mark, the interact prompt, the boss bar, the patrol's horizon, the crossing's strip): the tests of each measure the rects they draw at and stay.
