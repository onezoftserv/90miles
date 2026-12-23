## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). The run's end is the one page every player sees after every run, and it was the last window with the old look:

- How far the run got was a black strip 20 px tall with a white line, dots, and at its ends a palm and two blocks: ninety miles of sea that did not look like sea.
- The totals were plain words with a hole in "Duración:      41:11".
- A page of text about a person showed no person, and a death by shark showed no shark.
- Its buttons were the only ones of the menus without a picture.
- The libreta's days stood over their lines so tight that the letters touched.
- With four players, prizes and companions the window came within a few pixels of the screen's edge, and nothing kept it inside.

## What Changes

- **The Strait is painted**, 560×36: a Havana without light but for one window, the Morro's lamp and a moon on the water at one end; the sun coming up behind a lit Miami at the other. Each stop is an island, a shape far off until the raft reaches it. The raft leaves a wake from the shore, and the best run's flag floats on a buoy. The miles, the raft's trip and the words are the same.
- **Every total has its picture** (palm, sun, hourglass, two people, a page, the album), all in one centred row while they fit.
- **Each player's own head stands beside their fate**, breathing in a lit well if they made it, still and in a dark one if they did not. At the row's end is what they died of: the animal itself, or one of fourteen pictures (a dry jug, a plate with nothing, a plug out of its socket).
- **"Para el próximo viaje" has a mark before each line**, and prizes that are no thing (an ending, islands, people) show theirs in place of the star.
- **A line runs beside each heading**, and the libreta reads as a list: the day and the mile on the left, the line beside it.
- **The window never leaves the screen**: the list gives way first.

## Impact

- Specs: `ui-shell`, `libreta`.
- Code: `SummaryScreen`, `SummaryRow`, `JourneyStrip`, `PrizeRow`, the new `SummaryArt` resource (`summary_art.tres`), `LobbyCrew.figure_of`.
- Art: `journey_*.png` in `assets/art/ui/`, drawn by the new `tools/art/journey.py`.
- No rule, number, saved value or message changes, and no text.
